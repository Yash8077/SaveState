import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { describe, it } from "node:test";
import { findFixtureErrors, syncWrappedFixtures } from "./sync-wrapped-fixture.mjs";

describe("sync-wrapped-fixture", () => {
  it("keeps Flutter wrapped fixture copies identical to shared/wrapped and valid", () => {
    const results = syncWrappedFixtures({ checkOnly: true });
    assert.equal(results.length, 2);
    assert.ok(results.every((r) => r.status === "in-sync"));
  });

  it("rejects fixture contradictions that break build integrity", () => {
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
  });
});
