import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  computeLongestStreak,
  selectTrophyHighlights,
} from "./wrapped.server.ts";

describe("wrapped.server highlight selection and streak", () => {
  it("selects platinums first then gold, deduplicated per game, max 8", () => {
    const picked = selectTrophyHighlights([
      { game: "Balatro", coverUrl: "c1", tier: "gold", title: "Deck Master", desc: "A" },
      { game: "Balatro", coverUrl: "c1", tier: "silver", title: "Card Shark", desc: "B" },
      { game: "Astro Bot", coverUrl: "c2", tier: "platinum", title: "Star Hero", desc: "C" },
      { game: "Astro Bot", coverUrl: "c2", tier: "gold", title: "Nebula", desc: "D" },
      { game: "Elden Ring", coverUrl: "c3", tier: "platinum", title: "Elden Lord", desc: "E" },
      { game: "Metaphor", coverUrl: "c4", tier: "gold", title: "King", desc: "F" },
      { game: "Persona 3", coverUrl: "c5", tier: "platinum", title: "SEES", desc: "G" },
      { game: "Rebirth", coverUrl: "c6", tier: "gold", title: "Cetra", desc: "H" },
      { game: "Wukong", coverUrl: "c7", tier: "gold", title: "Relics", desc: "I" },
      { game: "Yakuza", coverUrl: "c8", tier: "platinum", title: "Aloha", desc: "J" },
      { game: "Hades II", coverUrl: "c9", tier: "gold", title: "Night", desc: "K" },
      { game: "Celeste", coverUrl: "c10", tier: "gold", title: "Summit", desc: "L" },
    ]);

    assert.equal(picked.length, 8);
    // All 4 platinums come before any gold
    assert.deepEqual(
      picked.slice(0, 4).map((h) => h.tier),
      ["platinum", "platinum", "platinum", "platinum"],
    );
    assert.deepEqual(
      picked.slice(4).map((h) => h.tier),
      ["gold", "gold", "gold", "gold"],
    );
    // No duplicate games (Astro Bot only included once as platinum)
    const uniqueGames = new Set(picked.map((h) => h.game));
    assert.equal(uniqueGames.size, 8);
    assert.equal(picked.find((h) => h.game === "Astro Bot")?.title, "Star Hero");
  });

  it("backfills unique platinum/gold highlights up to 5 when fewer games qualify", () => {
    const picked = selectTrophyHighlights([
      { game: "Astro Bot", coverUrl: "c1", tier: "platinum", title: "Astro-nomical!", desc: "All" },
      { game: "God of War", coverUrl: "c2", tier: "gold", title: "Last Wish", desc: "Ashes" },
      { game: "God of War", coverUrl: "c2", tier: "gold", title: "Chooser", desc: "Valkyrie" },
      { game: "God of War", coverUrl: "c2", tier: "gold", title: "Fire and Brimstone", desc: "Trials" },
      { game: "God of War", coverUrl: "c2", tier: "gold", title: "Darkness and Fog", desc: "Niflheim" },
    ]);

    assert.equal(picked.length, 5);
    assert.equal(picked[0]?.title, "Astro-nomical!");
    assert.equal(picked[1]?.game, "God of War");
    assert.equal(new Set(picked.map((h) => `${h.game}:${h.title}`)).size, 5);
  });

  it("computes consecutive calendar day streaks cleanly", () => {
    assert.equal(computeLongestStreak([]), 0);
    assert.equal(
      computeLongestStreak([
        "2026-01-01",
        "2026-01-02",
        "2026-01-03",
        "2026-01-08",
        "2026-01-09",
      ]),
      3,
    );
  });
});
