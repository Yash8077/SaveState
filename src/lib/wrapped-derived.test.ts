import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  WRAPPED_FIXTURES,
  loadWrappedFixture,
} from "./wrapped-demo.ts";
import {
  busiestMonth,
  busiestWeekday,
  computeSharePct,
  formatWrappedDay,
  hasTrophyHighlights,
  hasTrophySection,
  isEmptyWrapped,
  streakLabel,
  titlePosterSpec,
  visibleSlideIds,
} from "./wrapped-derived.ts";

describe("wrapped-derived and fixture contract", () => {
  it("keeps fixture-2026 sums internally consistent", () => {
    const data = WRAPPED_FIXTURES.withTrophies;
    const monthHours = data.months.reduce((sum, m) => sum + m.hours, 0);
    const weekdaySum = data.rhythm.weekdayHours.reduce((sum, h) => sum + h, 0);
    assert.equal(monthHours, data.totals.hours);
    assert.equal(weekdaySum, data.totals.hours);
    assert.ok(data.trophies?.available);
    const tierSum =
      data.trophies.tiers.platinum +
      data.trophies.tiers.gold +
      data.trophies.tiers.silver +
      data.trophies.tiers.bronze;
    assert.equal(tierSum, data.trophies.total);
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
