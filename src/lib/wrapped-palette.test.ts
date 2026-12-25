import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { ACCENTS, type Appearance } from "./appearance.ts";
import { contrastRatio, resolveWrappedPalette } from "./wrapped-palette.ts";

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
});
