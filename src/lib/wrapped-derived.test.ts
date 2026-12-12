import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  WRAPPED_FIXTURES,
  loadWrappedFixture,
} from "./wrapped-demo.ts";
import {
  assertValidWrappedContract,
  busiestMonth,
  busiestWeekday,
  computeSharePct,
  findWrappedContractErrors,
  formatWrappedDay,
  hasTrophyHighlights,
  hasTrophySection,
  isEmptyWrapped,
  lookingBackMosaic,
  streakLabel,
  titlePosterSpec,
  visibleSlideIds,
} from "./wrapped-derived.ts";

describe("wrapped-derived and fixture contract", () => {
  it("keeps both shared fixtures internally consistent via assertValidWrappedContract", () => {
    assertValidWrappedContract(WRAPPED_FIXTURES.withTrophies);
    assertValidWrappedContract(WRAPPED_FIXTURES.noTrophies);
    assert.equal(WRAPPED_FIXTURES.withTrophies.totals.gamesPlayed, 15);
    assert.ok(
      WRAPPED_FIXTURES.withTrophies.totals.newGamesTried <=
        WRAPPED_FIXTURES.withTrophies.totals.gamesPlayed,
    );
    assert.equal(lookingBackMosaic(WRAPPED_FIXTURES.withTrophies, 15).length, 15);
    assert.equal(lookingBackMosaic(WRAPPED_FIXTURES.noTrophies, 15).length, 12);
  });

  it("rejects contradictory totals, month sums, and trophy tier sums", () => {
    const base = WRAPPED_FIXTURES.withTrophies;
    assert.ok(
      findWrappedContractErrors({
        ...base,
        totals: { ...base.totals, gamesPlayed: 15, newGamesTried: 28 },
      }).some((e) => e.includes("newGamesTried")),
    );
    assert.ok(
      findWrappedContractErrors({
        ...base,
        totals: { ...base.totals, hours: base.totals.hours + 10 },
      }).some((e) => e.includes("month hours")),
    );
    assert.ok(
      findWrappedContractErrors({
        ...base,
        trophies: { ...base.trophies!, total: base.trophies!.total + 5 },
      }).some((e) => e.includes("tier sum")),
    );
  });

  it("gates trophy slides and Hall of Fame cleanly", () => {
    const full = visibleSlideIds(WRAPPED_FIXTURES.withTrophies);
    const noTrophies = visibleSlideIds(WRAPPED_FIXTURES.noTrophies);
    const noHall = visibleSlideIds({
      ...WRAPPED_FIXTURES.noTrophies,
      hallOfFame: [{ year: 2025, title: "Balatro", coverUrl: null }],
    });

    assert.equal(hasTrophySection(WRAPPED_FIXTURES.withTrophies), true);
    assert.equal(hasTrophyHighlights(WRAPPED_FIXTURES.withTrophies), true);
    assert.equal(hasTrophySection(WRAPPED_FIXTURES.noTrophies), false);
    assert.equal(full.length, 14);
    assert.equal(noTrophies.length, 11);
    assert.ok(!noTrophies.includes("trophies-happened"));
    assert.ok(!noTrophies.includes("you-earned-them"));
    assert.ok(!noTrophies.includes("remember-moments"));
    assert.equal(noHall.length, 10);
    assert.ok(!noHall.includes("hall-of-fame"));

    const nullHighlights = visibleSlideIds({
      ...WRAPPED_FIXTURES.withTrophies,
      trophies: {
        ...WRAPPED_FIXTURES.withTrophies.trophies!,
        highlights: null,
      },
    });
    assert.equal(nullHighlights.length, 13);
    assert.ok(!nullHighlights.includes("remember-moments"));
    assert.ok(nullHighlights.includes("trophies-happened"));
    assert.ok(nullHighlights.includes("you-earned-them"));
  });

  it("computes busiest weekday, busiest month, share pct, and poster spec", () => {
    const data = WRAPPED_FIXTURES.withTrophies;
    const weekday = busiestWeekday(data.rhythm.weekdayHours);
    assert.equal(weekday.shortLabel, "Sat");
    assert.equal(weekday.hours, 278);

    const month = busiestMonth(data.months);
    assert.equal(month?.month, 11);
    assert.equal(month?.name, "November");

    assert.equal(computeSharePct(312, 1428), 22);
    assert.equal(streakLabel(47), "Unstoppable 47\u2011day streak");
    assert.equal(formatWrappedDay("2026-11-14"), "14 Nov");

    const posterA = titlePosterSpec("Metaphor: ReFantazio");
    const posterB = titlePosterSpec("Metaphor: ReFantazio");
    assert.deepEqual(posterA, posterB);
    assert.ok(posterA.hue >= 0 && posterA.hue < 360);
  });

  it("supports empty and error variants in the fixture loader", async () => {
    const empty = await loadWrappedFixture("empty");
    assert.equal(isEmptyWrapped(empty), true);
    await assert.rejects(() => loadWrappedFixture("error"));
  });
});
