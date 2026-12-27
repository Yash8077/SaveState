import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { ACCENTS, type Appearance } from "./appearance.ts";
import {
  YEAR_THEME_REGISTRY,
  contrastRatio,
  resolveWrappedPalette,
} from "./wrapped-palette.ts";

describe("wrapped-palette WCAG AA contrast", () => {
  for (const mode of ["dynamic", "classic"] as const) {
    for (const isDark of [true, false]) {
      for (const accent of ACCENTS) {
        it(`${mode} / ${isDark ? "dark" : "light"} / ${accent.id} meets AA`, () => {
          const appearance: Appearance = {
            mode: isDark ? "dark" : "light",
            oled: false,
            accent: accent.id,
            dynamic: false,
            wrappedPalette: mode,
            appIcon: "flagships",
          };
          const p = resolveWrappedPalette(mode, appearance, isDark);

          assert.ok(contrastRatio(p.text, p.stageBg) >= 4.5, "text on stageBg");
          assert.ok(contrastRatio(p.text, p.panelHigh) >= 4.5, "text on panelHigh");
          assert.ok(contrastRatio(p.textMuted, p.panel) >= 4.5, "muted on panel");
          assert.ok(contrastRatio(p.heroText, p.heroBg) >= 4.5, "heroText on heroBg");
          assert.ok(contrastRatio(p.heroMuted, p.heroBg) >= 4.5, "heroMuted on heroBg");
          assert.ok(contrastRatio(p.heroText, p.introBg) >= 4.5, "heroText on introBg");
          assert.ok(contrastRatio(p.accentA, p.stageBg) >= 4.5, "accentA on stageBg");
          assert.ok(contrastRatio(p.accentB, p.stageBg) >= 4.5, "accentB on stageBg");
          assert.ok(contrastRatio(p.accentC, p.stageBg) >= 4.5, "accentC on stageBg");
          assert.ok(contrastRatio(p.onAccentA, p.accentA) >= 4.5, "onAccentA");
          assert.ok(contrastRatio(p.heroAccentA, p.heroBg) >= 4.5, "heroAccentA");
        });
      }
    }
  }

  for (const themeId of Object.keys(YEAR_THEME_REGISTRY)) {
    for (const isDark of [true, false]) {
      it(`year signature ${themeId} / ${isDark ? "dark" : "light"} meets AA`, () => {
        const appearance: Appearance = {
          mode: isDark ? "dark" : "light",
          oled: false,
          accent: "teal",
          dynamic: false,
          wrappedPalette: "year",
          appIcon: "flagships",
        };
        const p = resolveWrappedPalette("year", appearance, isDark, null, themeId);
        assert.ok(contrastRatio(p.text, p.stageBg) >= 4.5);
        assert.ok(contrastRatio(p.heroText, p.heroBg) >= 4.5);
        assert.ok(contrastRatio(p.accentA, p.stageBg) >= 4.5);
      });
    }
  }

  it("falls back to classic PS when themeId is missing or unknown", () => {
    const appearance: Appearance = {
      mode: "dark",
      oled: false,
      accent: "teal",
      dynamic: false,
      wrappedPalette: "year",
      appIcon: "flagships",
    };
    const classic = resolveWrappedPalette("classic", appearance, true);
    const missing = resolveWrappedPalette("year", appearance, true, null, undefined);
    const unknown = resolveWrappedPalette("year", appearance, true, null, "wrap-1999");
    assert.deepEqual(missing, classic);
    assert.deepEqual(unknown, classic);
  });
});
