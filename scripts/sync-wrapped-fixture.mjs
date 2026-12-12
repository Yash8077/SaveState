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

export function findFixtureErrors(data) {
  const errors = [];
  if (!data || typeof data !== "object") {
    return ["Fixture root must be a JSON object."];
  }
  const totals = data.totals ?? {};
  const topGames = Array.isArray(data.topGames) ? data.topGames : [];
  const mosaicGames = Array.isArray(data.mosaicGames) ? data.mosaicGames : [];
  const months = Array.isArray(data.months) ? data.months : [];
  const weekdayHours = Array.isArray(data.rhythm?.weekdayHours)
    ? data.rhythm.weekdayHours
    : [];

  if (totals.hours < 0 || totals.gamesPlayed < 0 || totals.newGamesTried < 0) {
    errors.push("Totals cannot contain negative values.");
  }
  if (totals.newGamesTried > totals.gamesPlayed) {
    errors.push(
      `newGamesTried (${totals.newGamesTried}) cannot exceed gamesPlayed (${totals.gamesPlayed}).`,
    );
  }
  if (totals.gamesPlayed < topGames.length) {
    errors.push(
      `gamesPlayed (${totals.gamesPlayed}) cannot be less than topGames (${topGames.length}).`,
    );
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
  const expectedMosaic = Math.min(15, totals.gamesPlayed ?? 0);
  if (mosaicGames.length !== expectedMosaic) {
    errors.push(
      `mosaicGames count (${mosaicGames.length}) must equal min(15, gamesPlayed) (${expectedMosaic}).`,
    );
  }

  const monthHoursSum = months.reduce((s, m) => s + (m?.hours ?? 0), 0);
  if (monthHoursSum !== totals.hours) {
    errors.push(
      `Sum of month hours (${monthHoursSum}) does not equal totals.hours (${totals.hours}).`,
    );
  }
  if (months.length === 12 && totals.gamesPlayed >= 12) {
    const distinctMonthGames = new Set(
      months
        .map((m) => String(m?.topGame?.title ?? "").trim().toLowerCase())
        .filter(Boolean),
    );
    if (distinctMonthGames.size < 12) {
      errors.push(
        `Expected 12 distinct month top games, got ${distinctMonthGames.size}.`,
      );
    }
  }

  if (weekdayHours.length !== 7) {
    errors.push(`Expected 7 weekdayHours values, got ${weekdayHours.length}.`);
  } else {
    const wSum = weekdayHours.reduce((s, h) => s + h, 0);
    if (wSum !== totals.hours) {
      errors.push(
        `Sum of weekdayHours (${wSum}) does not equal totals.hours (${totals.hours}).`,
      );
    }
  }

  if (data.trophies && data.trophies.available) {
    const t = data.trophies;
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
