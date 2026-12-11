import { copyFileSync, existsSync, mkdirSync, readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const SRC_DIR = join(ROOT, "shared", "wrapped");
const DEST_DIR = join(ROOT, "flutter_client", "assets", "wrapped");

export const WRAPPED_FIXTURES = [
  "fixture-2026.json",
  "fixture-2026-no-trophies.json",
];

export function syncWrappedFixtures({ checkOnly = false } = {}) {
  if (!checkOnly) mkdirSync(DEST_DIR, { recursive: true });
  const results = [];

  for (const name of WRAPPED_FIXTURES) {
    const src = join(SRC_DIR, name);
    const dest = join(DEST_DIR, name);
    if (!existsSync(src)) {
      throw new Error(`Missing source wrapped fixture: ${src}`);
    }

    if (checkOnly) {
      if (!existsSync(dest)) {
        throw new Error(`Out-of-sync wrapped fixture (missing): ${dest}`);
      }
      const a = readFileSync(src, "utf8");
      const b = readFileSync(dest, "utf8");
      if (a !== b) {
        throw new Error(`Out-of-sync wrapped fixture: ${dest}`);
      }
      results.push({ name, status: "in-sync" });
    } else {
      copyFileSync(src, dest);
      results.push({ name, status: "copied" });
    }
  }

  return results;
}

const isMain =
  process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isMain) {
  const checkOnly = process.argv.includes("--check");
  const out = syncWrappedFixtures({ checkOnly });
  for (const item of out) {
    console.log(`[wrapped-fixture] ${item.name}: ${item.status}`);
  }
}
