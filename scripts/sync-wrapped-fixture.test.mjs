import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { describe, it } from "node:test";
import {
  findFixtureErrors,
  syncWrappedFixtures,
} from "./sync-wrapped-fixture.mjs";

describe("sync-wrapped-fixture", () => {
  it("reports shared fixtures in sync with Flutter assets", () => {
    const results = syncWrappedFixtures({ checkOnly: true });
    assert.equal(results.length, 2);
    assert.ok(results.every((r) => r.status === "in-sync"));
  });

  it("keeps fixture-2026 trophy slides gated until per-user earn dates exist", () => {
    const real = JSON.parse(readFileSync("shared/wrapped/fixture-2026.json", "utf8"));
    const preview = JSON.parse(
      readFileSync("shared/wrapped/fixture-2026-trophies-preview.json", "utf8"),
    );
    assert.equal(real.trophies.hasEarnDates, false);
    assert.equal(preview.trophies.hasEarnDates, true);
    assert.equal(real.totals.newGamesTried, null);
    assert.equal(real.topGames[4].sessions, null);
  });

  it("rejects fixture contradictions that break contract integrity", () => {
    const valid = JSON.parse(readFileSync("shared/wrapped/fixture-2026.json", "utf8"));
    assert.equal(findFixtureErrors(valid).length, 0);

    const badNew = {
      ...valid,
      totals: { ...valid.totals, gamesPlayed: 15, newGamesTried: 28 },
    };
    assert.ok(findFixtureErrors(badNew).some((e) => e.includes("newGamesTried")));

    const badMonths = {
      ...valid,
      totals: { ...valid.totals, hours: valid.totals.hours + 25 },
    };
    assert.ok(findFixtureErrors(badMonths).some((e) => e.includes("month hours")));

    const badTrophies = {
      ...valid,
      trophies: { ...valid.trophies, total: valid.trophies.total + 1 },
    };
    assert.ok(findFixtureErrors(badTrophies).some((e) => e.includes("tier sum")));

    const missingGate = {
      ...valid,
      trophies: { ...valid.trophies, hasEarnDates: undefined },
    };
    assert.ok(findFixtureErrors(missingGate).some((e) => e.includes("hasEarnDates")));
  });
});
