import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { GAME_TYPE } from "./game-type.ts";
import {
  compactTitle,
  normalizeTitle,
  pickTitleMatch,
  TITLE_MATCH_MIN_SIMILARITY,
  titleSimilarity,
} from "./normalize-title.ts";

describe("normalizeTitle", () => {
  it("splits the trademark off Tekken 8", () => {
    assert.equal(normalizeTitle("TEKKEN™8"), "tekken 8");
    assert.equal(compactTitle("TEKKEN™8"), compactTitle("Tekken 8"));
  });

  it("keeps Marvel's Spider-Man 2 readable", () => {
    assert.equal(normalizeTitle("Marvel's Spider-Man 2"), "marvels spider man 2");
  });

  it("only changes case for plain titles", () => {
    assert.equal(normalizeTitle("It Takes Two"), "it takes two");
    assert.equal(normalizeTitle("All Mighty Tower"), "all mighty tower");
  });

  it("turns the Uncharted colon into a space and keeps Collection", () => {
    assert.equal(
      normalizeTitle("Uncharted: Legacy of Thieves Collection"),
      "uncharted legacy of thieves collection",
    );
  });

  it("strips a trailing edition or platform but leaves the numeral", () => {
    assert.equal(normalizeTitle("Tekken 8 Deluxe Edition"), "tekken 8");
    assert.equal(normalizeTitle("Tekken 8 PS5"), "tekken 8");
    assert.equal(normalizeTitle("VIII"), "viii");
  });
});

describe("pickTitleMatch", () => {
  it("rejects a different numeral", () => {
    const picked = pickTitleMatch("TEKKEN™8", [
      { title: "Tekken 7", gameType: GAME_TYPE.main_game },
    ]);
    assert.equal(picked, null);
    assert.ok(titleSimilarity("Tekken 8", "Tekken 7") < TITLE_MATCH_MIN_SIMILARITY);
  });

  it("prefers the main game over a remaster with the same name", () => {
    const picked = pickTitleMatch("Spider-Man", [
      { title: "Spider-Man", gameType: GAME_TYPE.remaster },
      { title: "Spider-Man", gameType: GAME_TYPE.main_game },
    ]);
    assert.equal(picked?.hit.gameType, GAME_TYPE.main_game);
  });
});
