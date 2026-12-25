import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { DEFAULT_APPEARANCE, parseAppearance } from "./appearance.ts";

describe("parseAppearance", () => {
  it("returns defaults for junk", () => {
    assert.deepEqual(parseAppearance(null), DEFAULT_APPEARANCE);
    assert.deepEqual(parseAppearance("nope"), DEFAULT_APPEARANCE);
  });

  it("keeps known fields and the new dynamic flag", () => {
    const parsed = parseAppearance({
      mode: "light",
      oled: true,
      accent: "rose",
      dynamic: true,
      wrappedPalette: "classic",
      appIcon: "legends",
    });
    assert.equal(parsed.mode, "light");
    assert.equal(parsed.oled, true);
    assert.equal(parsed.accent, "rose");
    assert.equal(parsed.dynamic, true);
    assert.equal(parsed.wrappedPalette, "classic");
    assert.equal(parsed.appIcon, "legends");
  });

  it("ignores unknown accents, modes, and icons", () => {
    const parsed = parseAppearance({
      mode: "neon",
      accent: "chartreuse",
      wrappedPalette: "retro",
      appIcon: "mario",
    });
    assert.equal(parsed.mode, "dark");
    assert.equal(parsed.accent, "teal");
    assert.equal(parsed.dynamic, false);
    assert.equal(parsed.wrappedPalette, "dynamic");
    assert.equal(parsed.appIcon, "flagships");
  });
});
