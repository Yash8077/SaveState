import type { CSSProperties } from "react";
import { ACCENTS, type Appearance } from "./appearance.ts";
import { TROPHY_TIER_COLORS } from "../components/wrapped/wrapped-tokens.ts";

export type WrappedColorSchemeChoice = "year" | "dynamic" | "classic";

export type WrappedYearThemeSpec = {
  id: string;
  label: string;
  introBg: string;
  heroBg: string;
  heroBorder: string;
  stageDark: string;
  panelDark: string;
  panelHighDark: string;
  borderDark: string;
  accentA: string;
  accentB: string;
  accentC: string;
  accentALight: string;
  accentBLight: string;
  accentCLight: string;
};

/** Signature palettes saved per year in `wrapped_snapshots.theme_id`. */
export const YEAR_THEME_REGISTRY: Record<string, WrappedYearThemeSpec> = {
  "wrap-2025": {
    id: "wrap-2025",
    label: "2025 Ember",
    introBg: "#5B1020",
    heroBg: "#16080C",
    heroBorder: "#4A1E2A",
    stageDark: "#120A0D",
    panelDark: "#1B1014",
    panelHighDark: "#24161B",
    borderDark: "#3F2630",
    accentA: "#FF786B",
    accentB: "#F5C451",
    accentC: "#FF9EB5",
    accentALight: "#B3261E",
    accentBLight: "#8A5B00",
    accentCLight: "#A6265E",
  },
  "wrap-2026": {
    id: "wrap-2026",
    label: "2026 Aurora",
    introBg: "#12296B",
    heroBg: "#090E1E",
    heroBorder: "#25345E",
    stageDark: "#0B1020",
    panelDark: "#12192E",
    panelHighDark: "#1A233E",
    borderDark: "#2E3B63",
    accentA: "#54D8FF",
    accentB: "#B599FF",
    accentC: "#4CE09B",
    accentALight: "#00668A",
    accentBLight: "#5B3CC4",
    accentCLight: "#0E7A4B",
  },
  "wrap-2027": {
    id: "wrap-2027",
    label: "2027 Verdant",
    introBg: "#0B3E31",
    heroBg: "#071411",
    heroBorder: "#1E4B3E",
    stageDark: "#081412",
    panelDark: "#0E1E1B",
    panelHighDark: "#142925",
    borderDark: "#25453E",
    accentA: "#42E3A4",
    accentB: "#F8C348",
    accentC: "#69C9FF",
    accentALight: "#0B6E4A",
    accentBLight: "#805900",
    accentCLight: "#006194",
  },
  "wrap-2028": {
    id: "wrap-2028",
    label: "2028 Copper",
    introBg: "#492412",
    heroBg: "#140D09",
    heroBorder: "#4A2E1E",
    stageDark: "#120E0B",
    panelDark: "#1B1511",
    panelHighDark: "#241C16",
    borderDark: "#403126",
    accentA: "#F7A15B",
    accentB: "#6FCBFF",
    accentC: "#FF8493",
    accentALight: "#994400",
    accentBLight: "#00628F",
    accentCLight: "#A62844",
  },
};

export function yearThemeAccent(themeId?: string | null): string {
  const spec = themeId ? YEAR_THEME_REGISTRY[themeId] : undefined;
  return spec?.accentA ?? "#48d2ff";
}

export function yearThemeLabel(themeId?: string | null): string {
  const spec = themeId ? YEAR_THEME_REGISTRY[themeId] : undefined;
  return spec?.label ?? "Classic PS";
}

export type WrappedPalette = {
  mode: WrappedColorSchemeChoice;
  isDark: boolean;
  stageBg: string;
  panel: string;
  panelHigh: string;
  border: string;
  text: string;
  textMuted: string;
  introBg: string;
  heroBg: string;
  heroBorder: string;
  heroText: string;
  heroMuted: string;
  accentA: string;
  accentB: string;
  accentC: string;
  onAccentA: string;
  onAccentB: string;
  onAccentC: string;
  heroAccentA: string;
  heroAccentB: string;
  heroAccentC: string;
};

type Rgb = { r: number; g: number; b: number };
type Hsl = { h: number; s: number; l: number };

function clamp(n: number, min = 0, max = 1): number {
  return Math.min(max, Math.max(min, n));
}

export function hexToRgb(hex: string): Rgb {
  const clean = hex.replace("#", "").trim();
  const full = clean.length === 3 ? clean.replace(/(.)/g, "$1$1") : clean;
  const n = Number.parseInt(full, 16);
  return { r: (n >> 16) & 255, g: (n >> 8) & 255, b: n & 255 };
}

export function rgbToHex({ r, g, b }: Rgb): string {
  const c = (v: number) => Math.round(clamp(v, 0, 255)).toString(16).padStart(2, "0");
  return `#${c(r)}${c(g)}${c(b)}`;
}

export function rgbToHsl({ r, g, b }: Rgb): Hsl {
  const rr = r / 255;
  const gg = g / 255;
  const bb = b / 255;
  const max = Math.max(rr, gg, bb);
  const min = Math.min(rr, gg, bb);
  const l = (max + min) / 2;
  if (max === min) return { h: 0, s: 0, l };
  const d = max - min;
  const s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
  let h = 0;
  if (max === rr) h = (gg - bb) / d + (gg < bb ? 6 : 0);
  else if (max === gg) h = (bb - rr) / d + 2;
  else h = (rr - gg) / d + 4;
  return { h: (h / 6) * 360, s, l };
}

export function hslToHex(hDeg: number, s: number, l: number): string {
  const h = (((hDeg % 360) + 360) % 360) / 360;
  const sat = clamp(s);
  const light = clamp(l);
  if (sat === 0) {
    const v = Math.round(light * 255);
    return rgbToHex({ r: v, g: v, b: v });
  }
  const hue2rgb = (p: number, q: number, t: number) => {
    let tt = t;
    if (tt < 0) tt += 1;
    if (tt > 1) tt -= 1;
    if (tt < 1 / 6) return p + (q - p) * 6 * tt;
    if (tt < 1 / 2) return q;
    if (tt < 2 / 3) return p + (q - p) * (2 / 3 - tt) * 6;
    return p;
  };
  const q = light < 0.5 ? light * (1 + sat) : light + sat - light * sat;
  const p = 2 * light - q;
  return rgbToHex({
    r: hue2rgb(p, q, h + 1 / 3) * 255,
    g: hue2rgb(p, q, h) * 255,
    b: hue2rgb(p, q, h - 1 / 3) * 255,
  });
}

export function mixHex(aHex: string, bHex: string, t: number): string {
  const a = hexToRgb(aHex);
  const b = hexToRgb(bHex);
  const w = clamp(t);
  return rgbToHex({
    r: a.r + (b.r - a.r) * w,
    g: a.g + (b.g - a.g) * w,
    b: a.b + (b.b - a.b) * w,
  });
}

export function relativeLuminance(hex: string): number {
  const { r, g, b } = hexToRgb(hex);
  const ch = (v: number) => {
    const s = v / 255;
    return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
  };
  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b);
}

export function contrastRatio(fgHex: string, bgHex: string): number {
  const l1 = relativeLuminance(fgHex);
  const l2 = relativeLuminance(bgHex);
  const hi = Math.max(l1, l2);
  const lo = Math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

export function ensureAA(fgHex: string, bgHex: string, minRatio = 4.5): string {
  if (contrastRatio(fgHex, bgHex) >= minRatio) return fgHex;
  const bgLum = relativeLuminance(bgHex);
  const lighten = bgLum < 0.35;
  const hsl = rgbToHsl(hexToRgb(fgHex));
  let lo = lighten ? hsl.l : 0.03;
  let hi = lighten ? 0.98 : hsl.l;
  let best = lighten ? hslToHex(hsl.h, hsl.s, 0.96) : hslToHex(hsl.h, hsl.s, 0.06);
  for (let i = 0; i < 16; i++) {
    const mid = (lo + hi) / 2;
    const candidate = hslToHex(hsl.h, hsl.s, mid);
    const ratio = contrastRatio(candidate, bgHex);
    if (ratio >= minRatio) {
      best = candidate;
      if (lighten) hi = mid;
      else lo = mid;
    } else {
      if (lighten) lo = mid;
      else hi = mid;
    }
  }
  return best;
}

export function pickReadableOn(bgHex: string, darkInk = "#081018", lightInk = "#f7fafc"): string {
  return contrastRatio(darkInk, bgHex) >= contrastRatio(lightInk, bgHex)
    ? ensureAA(darkInk, bgHex, 4.5)
    : ensureAA(lightInk, bgHex, 4.5);
}

function resolveSeedHex(appearance: Appearance, dynamicHex?: string | null): string {
  if (appearance.dynamic && dynamicHex) return dynamicHex;
  return (
    ACCENTS.find((item) => item.id === appearance.accent)?.accent ??
    ACCENTS[0].accent
  );
}

function buildDynamicPalette(seedHex: string, isDark: boolean, oled: boolean): WrappedPalette {
  const baseHsl = rgbToHsl(hexToRgb(seedHex));
  const h = baseHsl.h;
  const s = Math.max(0.45, Math.min(0.85, baseHsl.s || 0.6));

  // Role mapping matching Flutter Material 3 ColorScheme:
  // primary, tertiary (+56 deg), secondary (muted chroma -> harmonized toward primary)
  const primary = hslToHex(h, s, isDark ? 0.72 : 0.36);
  const tertiary = hslToHex(h + 56, Math.min(0.84, s * 0.96), isDark ? 0.74 : 0.37);
  const m3Secondary = hslToHex(h - 32, Math.max(0.22, s * 0.42), isDark ? 0.68 : 0.38);
  const harmonizedC = mixHex(m3Secondary, primary, 0.56);
  const harmonizedHsl = rgbToHsl(hexToRgb(harmonizedC));
  const accentCRaw = hslToHex(
    harmonizedHsl.h,
    Math.max(0.48, harmonizedHsl.s),
    isDark ? 0.72 : 0.36,
  );

  const stageBg = isDark
    ? oled
      ? "#030507"
      : hslToHex(h, 0.14, 0.08)
    : hslToHex(h, 0.18, 0.96);
  const panel = isDark
    ? hslToHex(h, 0.15, oled ? 0.07 : 0.12)
    : hslToHex(h, 0.16, 0.92);
  const panelHigh = isDark
    ? hslToHex(h, 0.16, oled ? 0.11 : 0.16)
    : "#ffffff";
  const border = isDark
    ? hslToHex(h, 0.14, 0.24)
    : hslToHex(h, 0.18, 0.8);

  const text = ensureAA(isDark ? hslToHex(h, 0.12, 0.94) : hslToHex(h, 0.22, 0.12), panelHigh, 7);
  const textMuted = ensureAA(isDark ? hslToHex(h, 0.1, 0.74) : hslToHex(h, 0.14, 0.36), panel, 4.5);

  // Dark hero & intro/outro preserved even in light mode for contrast & mood
  const primaryContainer = isDark ? hslToHex(h, Math.min(0.75, s), 0.17) : hslToHex(h, Math.min(0.72, s), 0.86);
  const introBg = isDark
    ? primaryContainer
    : hslToHex(rgbToHsl(hexToRgb(primaryContainer)).h, Math.min(0.72, s), 0.15);
  const heroBg = isDark ? hslToHex(h, 0.24, 0.1) : hslToHex(h, 0.32, 0.12);
  const heroBorder = hslToHex(h, 0.24, 0.26);
  const heroText = ensureAA(hslToHex(h, 0.14, 0.96), heroBg, 7);
  const heroMuted = ensureAA(hslToHex(h, 0.14, 0.78), heroBg, 4.5);

  const accentA = ensureAA(ensureAA(primary, stageBg, 4.5), panelHigh, 4.5);
  const accentB = ensureAA(ensureAA(tertiary, stageBg, 4.5), panelHigh, 4.5);
  const accentC = ensureAA(ensureAA(accentCRaw, stageBg, 4.5), panelHigh, 4.5);

  const heroAccentA = ensureAA(hslToHex(h, s, 0.74), heroBg, 4.5);
  const heroAccentB = ensureAA(hslToHex(h + 56, Math.min(0.84, s), 0.74), heroBg, 4.5);
  const heroAccentC = ensureAA(hslToHex(harmonizedHsl.h, Math.max(0.55, s * 0.75), 0.72), heroBg, 4.5);

  return {
    mode: "dynamic",
    isDark,
    stageBg,
    panel,
    panelHigh,
    border,
    text,
    textMuted,
    introBg,
    heroBg,
    heroBorder,
    heroText,
    heroMuted,
    accentA,
    accentB,
    accentC,
    onAccentA: pickReadableOn(accentA),
    onAccentB: pickReadableOn(accentB),
    onAccentC: pickReadableOn(accentC),
    heroAccentA,
    heroAccentB,
    heroAccentC,
  };
}

function buildClassicPalette(isDark: boolean, oled: boolean): WrappedPalette {
  const stageBg = isDark ? (oled ? "#040507" : "#101216") : "#f2f5fa";
  const panel = isDark ? (oled ? "#0d1016" : "#171a20") : "#e7ecf5";
  const panelHigh = isDark ? (oled ? "#141922" : "#1f242c") : "#ffffff";
  const border = isDark ? "#2c3442" : "#c7d1e3";

  const text = ensureAA(isDark ? "#f2f6fb" : "#101622", panelHigh, 7);
  const textMuted = ensureAA(isDark ? "#b8c2d1" : "#3d495e", panel, 4.5);

  const introBg = "#083494";
  const heroBg = "#0a0e1d";
  const heroBorder = "#253156";
  const heroText = "#f6f9ff";
  const heroMuted = "#c1cde6";

  const rawA = isDark ? "#48d2ff" : "#006994";
  const rawB = isDark ? "#b4f43c" : "#3a6b00";
  const rawC = isDark ? "#d64ef4" : "#9c16b8";

  const accentA = ensureAA(ensureAA(rawA, stageBg, 4.5), panelHigh, 4.5);
  const accentB = ensureAA(ensureAA(rawB, stageBg, 4.5), panelHigh, 4.5);
  const accentC = ensureAA(ensureAA(rawC, stageBg, 4.5), panelHigh, 4.5);

  return {
    mode: "classic",
    isDark,
    stageBg,
    panel,
    panelHigh,
    border,
    text,
    textMuted,
    introBg,
    heroBg,
    heroBorder,
    heroText,
    heroMuted,
    accentA,
    accentB,
    accentC,
    onAccentA: pickReadableOn(accentA),
    onAccentB: pickReadableOn(accentB),
    onAccentC: pickReadableOn(accentC),
    heroAccentA: "#48d2ff",
    heroAccentB: "#b4f43c",
    heroAccentC: "#df68ff",
  };
}

function buildYearPalette(
  spec: WrappedYearThemeSpec,
  isDark: boolean,
  oled: boolean,
): WrappedPalette {
  const stageBg = isDark ? (oled ? "#040507" : spec.stageDark) : "#f4f6fa";
  const panel = isDark ? (oled ? "#0b0d12" : spec.panelDark) : "#e9eef5";
  const panelHigh = isDark ? (oled ? "#12161e" : spec.panelHighDark) : "#ffffff";
  const border = isDark ? spec.borderDark : "#cbd5e3";

  const text = ensureAA(isDark ? "#f3f6fb" : "#101622", panelHigh, 7);
  const textMuted = ensureAA(isDark ? "#bbc5d4" : "#3f4b61", panel, 4.5);

  const heroText = ensureAA("#f6f9ff", spec.heroBg, 7);
  const heroMuted = ensureAA("#c3cee4", spec.heroBg, 4.5);

  const rawA = isDark ? spec.accentA : spec.accentALight;
  const rawB = isDark ? spec.accentB : spec.accentBLight;
  const rawC = isDark ? spec.accentC : spec.accentCLight;

  const accentA = ensureAA(ensureAA(rawA, stageBg, 4.5), panelHigh, 4.5);
  const accentB = ensureAA(ensureAA(rawB, stageBg, 4.5), panelHigh, 4.5);
  const accentC = ensureAA(ensureAA(rawC, stageBg, 4.5), panelHigh, 4.5);

  return {
    mode: "year",
    isDark,
    stageBg,
    panel,
    panelHigh,
    border,
    text,
    textMuted,
    introBg: spec.introBg,
    heroBg: spec.heroBg,
    heroBorder: spec.heroBorder,
    heroText,
    heroMuted,
    accentA,
    accentB,
    accentC,
    onAccentA: pickReadableOn(accentA),
    onAccentB: pickReadableOn(accentB),
    onAccentC: pickReadableOn(accentC),
    heroAccentA: ensureAA(spec.accentA, spec.heroBg, 4.5),
    heroAccentB: ensureAA(spec.accentB, spec.heroBg, 4.5),
    heroAccentC: ensureAA(spec.accentC, spec.heroBg, 4.5),
  };
}

export function resolveWrappedPalette(
  choice: WrappedColorSchemeChoice,
  appearance: Appearance,
  isDark: boolean,
  dynamicHex?: string | null,
  themeId?: string | null,
): WrappedPalette {
  if (choice === "classic") {
    return buildClassicPalette(isDark, appearance.oled);
  }
  if (choice === "year") {
    const spec = themeId ? YEAR_THEME_REGISTRY[themeId] : undefined;
    // Fall back to Classic PS if a theme ID is missing or unknown.
    if (!spec) {
      return buildClassicPalette(isDark, appearance.oled);
    }
    return buildYearPalette(spec, isDark, appearance.oled);
  }
  return buildDynamicPalette(
    resolveSeedHex(appearance, dynamicHex),
    isDark,
    appearance.oled,
  );
}

export function orderedAccents(
  palette: WrappedPalette,
  order: readonly [number, number, number],
  onHero = false,
): [string, string, string] {
  const list = onHero
    ? [palette.heroAccentA, palette.heroAccentB, palette.heroAccentC]
    : [palette.accentA, palette.accentB, palette.accentC];
  return [
    list[Math.abs(order[0]) % 3]!,
    list[Math.abs(order[1]) % 3]!,
    list[Math.abs(order[2]) % 3]!,
  ];
}

export function paletteToCssVars(palette: WrappedPalette): CSSProperties {
  return {
    "--w-stage-bg": palette.stageBg,
    "--w-panel": palette.panel,
    "--w-panel-high": palette.panelHigh,
    "--w-border": palette.border,
    "--w-text": palette.text,
    "--w-text-muted": palette.textMuted,
    "--w-intro-bg": palette.introBg,
    "--w-hero-bg": palette.heroBg,
    "--w-hero-border": palette.heroBorder,
    "--w-hero-text": palette.heroText,
    "--w-hero-muted": palette.heroMuted,
    "--w-accent-a": palette.accentA,
    "--w-accent-b": palette.accentB,
    "--w-accent-c": palette.accentC,
    "--w-on-accent-a": palette.onAccentA,
    "--w-on-accent-b": palette.onAccentB,
    "--w-on-accent-c": palette.onAccentC,
    "--w-hero-accent-a": palette.heroAccentA,
    "--w-hero-accent-b": palette.heroAccentB,
    "--w-hero-accent-c": palette.heroAccentC,
    "--w-trophy-platinum": TROPHY_TIER_COLORS.platinum,
    "--w-trophy-gold": TROPHY_TIER_COLORS.gold,
    "--w-trophy-silver": TROPHY_TIER_COLORS.silver,
    "--w-trophy-bronze": TROPHY_TIER_COLORS.bronze,
  } as CSSProperties;
}
