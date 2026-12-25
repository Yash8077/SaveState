#!/usr/bin/env node
/**
 * Nitro's Vercel bundle can emit a circular `_ssr/ssr.mjs` <-> `ssr2.mjs`
 * split that 500s at runtime (`__exportAll` called before initialization or
 * `ssr_exports` exported without a definition). Repair only those issues
 * using the build's own symbols (never hardcoded minified aliases), and leave
 * non-split or already-valid `ssr.mjs` bundles untouched.
 */
import { copyFileSync, existsSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const DEFAULT_ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");

/** Hoist `var __exportAll = ...` to a function declaration free of `__defProp` TDZ. */
export function hoistExportAll(src) {
  const declRe = /\b(?:var|let|const)\s+(__exportAll(?:\$\d+)?)\s*=\s*\(([^)]*)\)\s*=>\s*\{/g;
  let result = src;
  const matches = [...src.matchAll(declRe)];
  if (matches.length === 0) return src;

  for (let i = matches.length - 1; i >= 0; i -= 1) {
    const match = matches[i];
    const fnName = match[1];
    const params = match[2];
    const bodyStart = match.index + match[0].length;
    let depth = 1;
    let pos = bodyStart;
    while (pos < result.length && depth > 0) {
      const ch = result[pos];
      if (ch === "{") depth += 1;
      else if (ch === "}") depth -= 1;
      pos += 1;
    }
    if (depth !== 0) continue;

    let end = pos;
    if (result[end] === ";") end += 1;

    const rawBody = result.slice(bodyStart, pos - 1);
    const safeBody = rawBody.replace(
      /\b__defProp(?:\$\d+)?\s*\(/g,
      "Object.defineProperty(",
    );
    const replacement = `function ${fnName}(${params}) {${safeBody}}`;
    result = result.slice(0, match.index) + replacement + result.slice(end);
  }

  return result;
}

/** Parse `{ local, exported }` pairs from a final `export { ... }` statement. */
export function findFinalExportBlock(src) {
  const exportRe = /\bexport\s*\{([^}]*)\}\s*;?/g;
  let last = null;
  for (const m of src.matchAll(exportRe)) {
    last = m;
  }
  if (!last) return null;

  const entries = last[1]
    .split(",")
    .map((part) => part.trim())
    .filter(Boolean)
    .map((part) => {
      const m = part.match(/^([$\w]+)(?:\s+as\s+([$\w]+))?$/);
      if (!m) return null;
      return { local: m[1], exported: m[2] ?? m[1] };
    })
    .filter(Boolean);

  return { index: last.index, entries };
}

/** Patch a split `_ssr/ssr.mjs` source string without changing its own aliases. */
export function patchSplitSsrSource(rawSrc) {
  let src = hoistExportAll(rawSrc);
  const hoisted = src !== rawSrc;
  let injectedSsrExports = false;

  const exportBlock = findFinalExportBlock(src);
  if (exportBlock) {
    const exportsSsrExports = exportBlock.entries.some(
      (entry) => entry.local === "ssr_exports",
    );
    const definesSsrExports =
      /\b(?:const|let|var|function)\s+ssr_exports\b/.test(src) ||
      /\bimport\s*\{[^}]*\bssr_exports\b[^}]*\}\s*from\b/.test(src);

    if (exportsSsrExports && !definesSsrExports) {
      const namespaceEntries = exportBlock.entries.filter(
        (entry) => entry.local !== "ssr_exports",
      );
      const props = namespaceEntries
        .map((entry) => `${JSON.stringify(entry.exported)}: ${entry.local}`)
        .join(", ");
      const objLiteral = `{ ${props} }`;
      const definition =
        `const __ssrNamespace = ${objLiteral};\n` +
        `const ssr_exports = Object.assign(\n` +
        `\tPromise.resolve(__ssrNamespace),\n` +
        `\t__ssrNamespace,\n` +
        `);\n`;
      src =
        src.slice(0, exportBlock.index) +
        definition +
        src.slice(exportBlock.index);
      injectedSsrExports = true;
    }
  }

  return { src, hoisted, injectedSsrExports, changed: src !== rawSrc };
}

export function patchNitroBuild(root = DEFAULT_ROOT) {
  const funcDir = join(root, ".vercel/output/functions/__server.func");
  const ssrDir = join(funcDir, "_ssr");
  const ssrPath = join(ssrDir, "ssr.mjs");
  const ssr2Path = join(ssrDir, "ssr2.mjs");

  let ssrStatus = "missing";
  if (existsSync(ssrPath) && existsSync(ssr2Path)) {
    const raw = readFileSync(ssrPath, "utf8");
    const patched = patchSplitSsrSource(raw);
    if (patched.changed) {
      writeFileSync(ssrPath, patched.src);
      ssrStatus = `patched(hoist=${patched.hoisted},ssr_exports=${patched.injectedSsrExports})`;
    } else {
      ssrStatus = "split-ok";
    }
  } else if (existsSync(ssrPath)) {
    ssrStatus = "single-ok";
  }

  const pgliteDir = join(root, "node_modules/@electric-sql/pglite/dist");
  const libsDir = join(funcDir, "_libs");
  let copiedLibs = 0;
  for (const name of ["pglite.data", "pglite.wasm", "initdb.wasm", "initdb.js"]) {
    const from = join(pgliteDir, name);
    const to = join(libsDir, name);
    if (existsSync(from) && existsSync(libsDir) && !existsSync(to)) {
      copyFileSync(from, to);
      copiedLibs += 1;
    }
  }

  return { ssrStatus, copiedLibs };
}

const isMain =
  process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isMain) {
  const result = patchNitroBuild();
  console.log(
    `[patch-nitro-ssr] ssr=${result.ssrStatus} pgliteCopied=${result.copiedLibs}`,
  );
}
