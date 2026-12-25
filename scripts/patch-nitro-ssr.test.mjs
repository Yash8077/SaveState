import assert from "node:assert/strict";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { after, describe, it } from "node:test";
import { pathToFileURL } from "node:url";
import {
  patchNitroBuild,
  patchSplitSsrSource,
} from "./patch-nitro-ssr.mjs";

const tempDirs = [];

function makeTempRoot() {
  const dir = mkdtempSync(join(tmpdir(), "patch-nitro-ssr-"));
  tempDirs.push(dir);
  return dir;
}

after(() => {
  for (const dir of tempDirs) {
    rmSync(dir, { recursive: true, force: true });
  }
});

describe("patch-nitro-ssr", () => {
  it("repairs circular __exportAll TDZ and injects dynamic ssr_exports with shifted aliases", async () => {
    const root = makeTempRoot();
    const ssrDir = join(root, ".vercel/output/functions/__server.func/_ssr");
    mkdirSync(ssrDir, { recursive: true });

    // ssr2 imports hoisted __exportAll as `d` from ssr.mjs and invokes it
    // at top level, while exporting server_default (`f`) and server_exports (`g`)
    // under shifted aliases (NOT the old { a, c, i, n, o, r, s, t } set).
    writeFileSync(
      join(ssrDir, "ssr2.mjs"),
      `import { d as __exportAll } from "./ssr.mjs";
const setCookie = (name, val) => name + "=" + val;
const server_exports = __exportAll({ setCookie: () => setCookie });
const server_default = { fetch: async () => "ok" };
export { server_default as f, server_exports as g };
`,
    );

    writeFileSync(
      join(ssrDir, "ssr.mjs"),
      `import { f as server_default, g as server_exports } from "./ssr2.mjs";
var __defProp = Object.defineProperty;
var __exportAll = (all, no_symbols) => {
\tlet target = {};
\tfor (var name in all) __defProp(target, name, {
\t\tget: all[name],
\t\tenumerable: true
\t});
\tif (!no_symbols) __defProp(target, Symbol.toStringTag, { value: "Module" });
\treturn target;
};
export { __exportAll as d, server_default as default, ssr_exports as z, server_exports as u };
`,
    );

    const beforeStatus = patchNitroBuild(root);
    assert.equal(beforeStatus.ssrStatus, "patched(hoist=true,ssr_exports=true)");

    const patchedSsr = readFileSync(join(ssrDir, "ssr.mjs"), "utf8");
    assert.match(patchedSsr, /^function __exportAll\(all, no_symbols\)/m);
    assert.ok(!patchedSsr.includes("__defProp("));

    // Dynamically import the repaired circular ESM graph in Node!
    const mod = await import(pathToFileURL(join(ssrDir, "ssr.mjs")).href);
    assert.equal(await mod.default.fetch(), "ok");

    // Simulate ssr-renderer (`n.z`) and server dynamic import (`n.z` -> `n.u`)
    const ns = await Promise.resolve(mod.z);
    assert.equal(await ns.default.fetch(), "ok");
    const serverMod = await Promise.resolve(ns).then((x) => x.u);
    assert.equal(serverMod.setCookie("k", "v"), "k=v");
  });

  it("leaves single-file ssr.mjs untouched when ssr2.mjs is absent", () => {
    const root = makeTempRoot();
    const ssrDir = join(root, ".vercel/output/functions/__server.func/_ssr");
    mkdirSync(ssrDir, { recursive: true });
    const original = `export const ok = true;\n`;
    writeFileSync(join(ssrDir, "ssr.mjs"), original);

    const result = patchNitroBuild(root);
    assert.equal(result.ssrStatus, "single-ok");
    assert.equal(readFileSync(join(ssrDir, "ssr.mjs"), "utf8"), original);
  });

  it("does not duplicate ssr_exports when already defined or imported", () => {
    const raw = `const ssr_exports = { default: server_default };
export{server_default as default,ssr_exports as s};
`;
    const result = patchSplitSsrSource(raw);
    assert.equal(result.changed, false);
    assert.equal(result.injectedSsrExports, false);
  });

  it("handles minified export{...} without spaces", () => {
    const raw = `import { a as server_default, b as server_exports } from "./ssr2.mjs";
export{server_default as default,ssr_exports as s,server_exports as u};
`;
    const result = patchSplitSsrSource(raw);
    assert.equal(result.injectedSsrExports, true);
    assert.match(result.src, /"u": server_exports/);
    assert.match(result.src, /"default": server_default/);
  });
});
