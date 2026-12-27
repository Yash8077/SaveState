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
    assertValidWrappedContract(WRAPPED_FIXTURES.real2026);
    assertValidWrappedContract(WRAPPED_FIXTURES.trophiesPreview);
    assert.equal(WRAPPED_FIXTURES.real2026.totals.hours, 126);
    assert.equal(WRAPPED_FIXTURES.real2026.totals.gamesPlayed, 15);
    assert.equal(WRAPPED_FIXTURES.real2026.totals.newGamesTried, null);
    assert.equal(WRAPPED_FIXTURES.real2026.topGames[4]?.sessions, null);
    assert.equal(lookingBackMosaic(WRAPPED_FIXTURES.real2026, 15).length, 5);
  });

  it("rejects contradictory totals, month sums, and trophy tier sums", () => {
    const base = WRAPPED_FIXTURES.trophiesPreview;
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

  it("gates trophy slides strictly on per-user earn dates and Hall of Fame cleanly", () => {
    const gated = visibleSlideIds(WRAPPED_FIXTURES.real2026);
    const preview = visibleSlideIds(WRAPPED_FIXTURES.trophiesPreview);
    const withHall = visibleSlideIds({
      ...WRAPPED_FIXTURES.real2026,
      hallOfFame: [
        { year: 2025, title: "Balatro", coverUrl: null },
        { year: 2024, title: "ASTRO BOT", coverUrl: null },
      ],
    });

    assert.equal(hasTrophySection(WRAPPED_FIXTURES.real2026), false);
    assert.equal(hasTrophyHighlights(WRAPPED_FIXTURES.real2026), false);
    assert.equal(hasTrophySection(WRAPPED_FIXTURES.trophiesPreview), true);
    assert.equal(hasTrophyHighlights(WRAPPED_FIXTURES.trophiesPreview), true);

    assert.equal(gated.length, 10);
    assert.ok(!gated.includes("trophies-happened"));
    assert.ok(!gated.includes("you-earned-them"));
    assert.ok(!gated.includes("remember-moments"));
    assert.ok(!gated.includes("hall-of-fame"));

    assert.equal(preview.length, 13);
    assert.ok(preview.includes("trophies-happened"));
    assert.ok(preview.includes("you-earned-them"));
    assert.ok(preview.includes("remember-moments"));

    assert.equal(withHall.length, 11);
    assert.ok(withHall.includes("hall-of-fame"));
    assert.equal(withHall.indexOf("hall-of-fame"), withHall.indexOf("thank-you") - 1);

    const withOneYear = visibleSlideIds({
      ...WRAPPED_FIXTURES.real2026,
      hallOfFame: [{ year: 2025, title: "Balatro", coverUrl: null, hours: 80, themeId: "wrap-2025" }],
    });
    assert.ok(withOneYear.includes("hall-of-fame"));
    assert.equal(withOneYear.indexOf("hall-of-fame"), withOneYear.indexOf("thank-you") - 1);

    const nullHighlights = visibleSlideIds({
      ...WRAPPED_FIXTURES.trophiesPreview,
      trophies: {
        ...WRAPPED_FIXTURES.trophiesPreview.trophies!,
        highlights: null,
      },
    });
    assert.equal(nullHighlights.length, 12);
    assert.ok(!nullHighlights.includes("remember-moments"));
    assert.ok(nullHighlights.includes("trophies-happened"));
    assert.ok(nullHighlights.includes("you-earned-them"));
  });

  it("computes real Aug-Dec 2026 busiest weekday, busiest month, share pct, and poster spec", () => {
    const data = WRAPPED_FIXTURES.real2026;
    const weekday = busiestWeekday(data.rhythm.weekdayHours);
    assert.equal(weekday.shortLabel, "Tue");
    assert.equal(weekday.hours, 30);
    assert.equal(weekday.pct, 24);

    const month = busiestMonth(data.months);
    assert.equal(month?.month, 8);
    assert.equal(month?.name, "August");

    assert.equal(computeSharePct(44, 126), 35);
    assert.equal(streakLabel(7), "Longest streak: 7 days");
    assert.equal(formatWrappedDay("2026-08-29"), "29 Aug");

    const posterA = titlePosterSpec("Uncharted: The Nathan Drake Collection");
    const posterB = titlePosterSpec("Uncharted: The Nathan Drake Collection");
    assert.deepEqual(posterA, posterB);
    assert.ok(posterA.hue >= 0 && posterA.hue < 360);
  });

  it("supports empty and error variants in the fixture loader", async () => {
    const empty = await loadWrappedFixture("empty");
    assert.equal(isEmptyWrapped(empty), true);
    await assert.rejects(() => loadWrappedFixture("error"));
  });
});
