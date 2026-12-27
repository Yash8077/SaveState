import { copyFileSync, existsSync, mkdirSync, readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(__dirname, "..");

export const WRAPPED_FIXTURES = [
  "fixture-2026.json",
  "fixture-2026-trophies-preview.json",
];

const SRC_DIR = join(ROOT, "shared", "wrapped");
const DEST_DIR = join(ROOT, "flutter_client", "assets", "wrapped");

/**
 * Validates internal consistency of a Wrapped JSON fixture so contradictions
 * cannot slip into either web or Flutter bundles.
 */
export function findFixtureErrors(data) {
  const errors = [];
  if (!data || typeof data !== "object") {
    return ["Fixture root must be a JSON object."];
  }
  if (data.schema !== 1 && data.schema !== 2) {
    errors.push(`Expected schema === 1 or 2, got ${JSON.stringify(data.schema)}.`);
  }
  const totals = data.totals ?? {};
  const topGames = Array.isArray(data.topGames) ? data.topGames : [];
  const mosaicGames = Array.isArray(data.mosaicGames) ? data.mosaicGames : [];
  const months = Array.isArray(data.months) ? data.months : [];
  const weekdayHours = Array.isArray(data.rhythm?.weekdayHours)
    ? data.rhythm.weekdayHours
    : [];

  if (totals.hours < 0 || totals.gamesPlayed < 0) {
    errors.push("Totals cannot contain negative values.");
  }
  if (totals.newGamesTried !== null && totals.newGamesTried !== undefined) {
    if (typeof totals.newGamesTried !== "number" || totals.newGamesTried < 0) {
      errors.push("totals.newGamesTried must be a non-negative integer or null.");
    } else if (totals.newGamesTried > totals.gamesPlayed) {
      errors.push(
        `newGamesTried (${totals.newGamesTried}) cannot exceed gamesPlayed (${totals.gamesPlayed}).`,
      );
    }
  }
  if (totals.gamesPlayed < topGames.length) {
    errors.push(
      `gamesPlayed (${totals.gamesPlayed}) cannot be less than topGames (${topGames.length}).`,
    );
  }
  for (const g of topGames) {
    if (g.sessions !== null && g.sessions !== undefined) {
      if (typeof g.sessions !== "number" || g.sessions < 0) {
        errors.push(`topGames rank ${g.rank} sessions must be >= 0 or null.`);
      }
    }
  }

  const mosaicSeen = new Set();
  for (const item of mosaicGames) {
    const key = String(item?.title ?? "").trim().toLowerCase();
    if (!key) {
      errors.push("mosaicGames contains an empty title.");
    } else if (mosaicSeen.has(key)) {
      errors.push(`Duplicate title "${item.title}" in mosaicGames.`);
    } else {
      mosaicSeen.add(key);
    }
  }
  const maxMosaic = Math.min(15, totals.gamesPlayed ?? 0);
  if (mosaicGames.length > maxMosaic) {
    errors.push(
      `mosaicGames count (${mosaicGames.length}) exceeds min(15, gamesPlayed) (${maxMosaic}).`,
    );
  }

  const monthHoursSum = months.reduce((s, m) => s + (m?.hours ?? 0), 0);
  if (months.length > 0 && monthHoursSum !== totals.hours) {
    errors.push(
      `Sum of month hours (${monthHoursSum}) does not equal totals.hours (${totals.hours}).`,
    );
  }

  if (weekdayHours.length !== 7) {
    errors.push(`Expected 7 weekdayHours values, got ${weekdayHours.length}.`);
  } else {
    const wSum = weekdayHours.reduce((s, h) => s + h, 0);
    // Allow small rounding tolerance (e.g. 125 vs 126 when daily/weekday hours are rounded integers).
    if (Math.abs(wSum - totals.hours) > 2) {
      errors.push(
        `Sum of weekdayHours (${wSum}) differs from totals.hours (${totals.hours}) by more than 2h.`,
      );
    }
  }

  if (data.trophies && typeof data.trophies === "object") {
    const t = data.trophies;
    if (typeof t.hasEarnDates !== "boolean") {
      errors.push("trophies.hasEarnDates must be a boolean.");
    }
    const tiers = t.tiers ?? {};
    const tierSum =
      (tiers.platinum ?? 0) +
      (tiers.gold ?? 0) +
      (tiers.silver ?? 0) +
      (tiers.bronze ?? 0);
    if (tierSum !== t.total) {
      errors.push(
        `Trophy tier sum (${tierSum}) does not equal trophies.total (${t.total}).`,
      );
    }
    let mTotal = 0;
    let hasMonthTrophies = false;
    for (const m of months) {
      if (!m?.trophies) continue;
      hasMonthTrophies = true;
      const mt = m.trophies;
      const subSum =
        (mt.platinum ?? 0) +
        (mt.gold ?? 0) +
        (mt.silver ?? 0) +
        (mt.bronze ?? 0);
      if (subSum !== mt.total) {
        errors.push(
          `Month ${m.month} trophy tier sum (${subSum}) != month total (${mt.total}).`,
        );
      }
      mTotal += mt.total;
    }
    if (hasMonthTrophies && mTotal !== t.total) {
      errors.push(
        `Sum of monthly trophies (${mTotal}) does not equal trophies.total (${t.total}).`,
      );
    }
  }

  return errors;
}

export function syncWrappedFixtures({ checkOnly = false } = {}) {
  if (!checkOnly) mkdirSync(DEST_DIR, { recursive: true });
  const results = [];

  for (const name of WRAPPED_FIXTURES) {
    const src = join(SRC_DIR, name);
    const dest = join(DEST_DIR, name);
    if (!existsSync(src)) {
      throw new Error(`Missing source wrapped fixture: ${src}`);
    }
    const rawText = readFileSync(src, "utf8");
    const parsed = JSON.parse(rawText);
    const validationErrors = findFixtureErrors(parsed);
    if (validationErrors.length > 0) {
      throw new Error(
        `Invalid wrapped fixture (${name}):\n- ${validationErrors.join("\n- ")}`,
      );
    }

    if (checkOnly) {
      if (!existsSync(dest)) {
        throw new Error(`Out-of-sync wrapped fixture (missing): ${dest}`);
      }
      const b = readFileSync(dest, "utf8");
      if (rawText !== b) {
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
