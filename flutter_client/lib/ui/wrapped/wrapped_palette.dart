import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../state/theme_controller.dart';

class WrappedYearThemeSpec {
  final String id;
  final String label;
  final Color introBg;
  final Color heroBg;
  final Color heroBorder;
  final Color stageDark;
  final Color panelDark;
  final Color panelHighDark;
  final Color borderDark;
  final Color accentA;
  final Color accentB;
  final Color accentC;
  final Color accentALight;
  final Color accentBLight;
  final Color accentCLight;

  const WrappedYearThemeSpec({
    required this.id,
    required this.label,
    required this.introBg,
    required this.heroBg,
    required this.heroBorder,
    required this.stageDark,
    required this.panelDark,
    required this.panelHighDark,
    required this.borderDark,
    required this.accentA,
    required this.accentB,
    required this.accentC,
    required this.accentALight,
    required this.accentBLight,
    required this.accentCLight,
  });
}

const Map<String, WrappedYearThemeSpec> wrappedYearThemes = {
  'wrap-2025': WrappedYearThemeSpec(
    id: 'wrap-2025',
    label: '2025 Ember',
    introBg: Color(0xFF5B1020),
    heroBg: Color(0xFF16080C),
    heroBorder: Color(0xFF4A1E2A),
    stageDark: Color(0xFF120A0D),
    panelDark: Color(0xFF1B1014),
    panelHighDark: Color(0xFF24161B),
    borderDark: Color(0xFF3F2630),
    accentA: Color(0xFFFF786B),
    accentB: Color(0xFFF5C451),
    accentC: Color(0xFFFF9EB5),
    accentALight: Color(0xFFB3261E),
    accentBLight: Color(0xFF8A5B00),
    accentCLight: Color(0xFFA6265E),
  ),
  'wrap-2026': WrappedYearThemeSpec(
    id: 'wrap-2026',
    label: '2026 Aurora',
    introBg: Color(0xFF12296B),
    heroBg: Color(0xFF090E1E),
    heroBorder: Color(0xFF25345E),
    stageDark: Color(0xFF0B1020),
    panelDark: Color(0xFF12192E),
    panelHighDark: Color(0xFF1A233E),
    borderDark: Color(0xFF2E3B63),
    accentA: Color(0xFF54D8FF),
    accentB: Color(0xFFB599FF),
    accentC: Color(0xFF4CE09B),
    accentALight: Color(0xFF00668A),
    accentBLight: Color(0xFF5B3CC4),
    accentCLight: Color(0xFF0E7A4B),
  ),
  'wrap-2027': WrappedYearThemeSpec(
    id: 'wrap-2027',
    label: '2027 Verdant',
    introBg: Color(0xFF0B3E31),
    heroBg: Color(0xFF071411),
    heroBorder: Color(0xFF1E4B3E),
    stageDark: Color(0xFF081412),
    panelDark: Color(0xFF0E1E1B),
    panelHighDark: Color(0xFF142925),
    borderDark: Color(0xFF25453E),
    accentA: Color(0xFF42E3A4),
    accentB: Color(0xFFF8C348),
    accentC: Color(0xFF69C9FF),
    accentALight: Color(0xFF0B6E4A),
    accentBLight: Color(0xFF805900),
    accentCLight: Color(0xFF006194),
  ),
  'wrap-2028': WrappedYearThemeSpec(
    id: 'wrap-2028',
    label: '2028 Copper',
    introBg: Color(0xFF492412),
    heroBg: Color(0xFF140D09),
    heroBorder: Color(0xFF4A2E1E),
    stageDark: Color(0xFF120E0B),
    panelDark: Color(0xFF1B1511),
    panelHighDark: Color(0xFF241C16),
    borderDark: Color(0xFF403126),
    accentA: Color(0xFFF7A15B),
    accentB: Color(0xFF6FCBFF),
    accentC: Color(0xFFFF8493),
    accentALight: Color(0xFF994400),
    accentBLight: Color(0xFF00628F),
    accentCLight: Color(0xFFA62844),
  ),
};

Color yearThemeAccent(String? themeId) =>
    wrappedYearThemes[themeId]?.accentA ?? const Color(0xFF48D2FF);

String yearThemeLabel(String? themeId) =>
    wrappedYearThemes[themeId]?.label ?? 'Classic PS';

class WrappedPalette {
  final WrappedColorMode mode;
  final bool isDark;
  final Color stageBg;
  final Color panel;
  final Color panelHigh;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color introBg;
  final Color heroBg;
  final Color heroBorder;
  final Color heroText;
  final Color heroMuted;
  final Color accentA;
  final Color accentB;
  final Color accentC;
  final Color onAccentA;
  final Color onAccentB;
  final Color onAccentC;
  final Color heroAccentA;
  final Color heroAccentB;
  final Color heroAccentC;

  const WrappedPalette({
    required this.mode,
    required this.isDark,
    required this.stageBg,
    required this.panel,
    required this.panelHigh,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.introBg,
    required this.heroBg,
    required this.heroBorder,
    required this.heroText,
    required this.heroMuted,
    required this.accentA,
    required this.accentB,
    required this.accentC,
    required this.onAccentA,
    required this.onAccentB,
    required this.onAccentC,
    required this.heroAccentA,
    required this.heroAccentB,
    required this.heroAccentC,
  });

  List<Color> orderedAccents(List<int> order, {bool onHero = false}) {
    final pool = onHero
        ? [heroAccentA, heroAccentB, heroAccentC]
        : [accentA, accentB, accentC];
    return [
      pool[(order.isNotEmpty ? order[0] : 0).abs() % 3],
      pool[(order.length > 1 ? order[1] : 1).abs() % 3],
      pool[(order.length > 2 ? order[2] : 2).abs() % 3],
    ];
  }

  factory WrappedPalette.of(
    BuildContext context,
    WrappedColorMode mode, {
    String? themeId,
  }) {
    final cs = Theme.of(context).colorScheme;
    final dark = cs.brightness == Brightness.dark;
    if (mode == WrappedColorMode.classic) {
      return WrappedPalette.classic(isDark: dark);
    }
    if (mode == WrappedColorMode.year) {
      final spec = themeId != null ? wrappedYearThemes[themeId] : null;
      // Fall back to Classic PS if a theme ID is missing or unknown.
      if (spec == null) return WrappedPalette.classic(isDark: dark);
      return WrappedPalette.forYear(spec, isDark: dark);
    }
    return WrappedPalette.fromColorScheme(cs);
  }

  factory WrappedPalette.forYear(
    WrappedYearThemeSpec spec, {
    required bool isDark,
  }) {
    final stageBg = isDark ? spec.stageDark : const Color(0xFFF4F6FA);
    final panel = isDark ? spec.panelDark : const Color(0xFFE9EEF5);
    final panelHigh = isDark ? spec.panelHighDark : const Color(0xFFFFFFFF);
    final border = isDark ? spec.borderDark : const Color(0xFFCBD5E3);
    final text = _ensureAA(
      isDark ? const Color(0xFFF3F6FB) : const Color(0xFF101622),
      panelHigh,
      7.0,
    );
    final textMuted = _ensureAA(
      isDark ? const Color(0xFFBBC5D4) : const Color(0xFF3F4B61),
      panel,
      4.5,
    );
    final heroText = _ensureAA(const Color(0xFFF6F9FF), spec.heroBg, 7.0);
    final heroMuted = _ensureAA(const Color(0xFFC3CEE4), spec.heroBg, 4.5);

    final rawA = isDark ? spec.accentA : spec.accentALight;
    final rawB = isDark ? spec.accentB : spec.accentBLight;
    final rawC = isDark ? spec.accentC : spec.accentCLight;
    final accentA = _ensureAA(_ensureAA(rawA, stageBg, 4.5), panelHigh, 4.5);
    final accentB = _ensureAA(_ensureAA(rawB, stageBg, 4.5), panelHigh, 4.5);
    final accentC = _ensureAA(_ensureAA(rawC, stageBg, 4.5), panelHigh, 4.5);

    return WrappedPalette(
      mode: WrappedColorMode.year,
      isDark: isDark,
      stageBg: stageBg,
      panel: panel,
      panelHigh: panelHigh,
      border: border,
      text: text,
      textMuted: textMuted,
      introBg: spec.introBg,
      heroBg: spec.heroBg,
      heroBorder: spec.heroBorder,
      heroText: heroText,
      heroMuted: heroMuted,
      accentA: accentA,
      accentB: accentB,
      accentC: accentC,
      onAccentA: _pickOn(accentA),
      onAccentB: _pickOn(accentB),
      onAccentC: _pickOn(accentC),
      heroAccentA: _ensureAA(spec.accentA, spec.heroBg, 4.5),
      heroAccentB: _ensureAA(spec.accentB, spec.heroBg, 4.5),
      heroAccentC: _ensureAA(spec.accentC, spec.heroBg, 4.5),
    );
  }

  factory WrappedPalette.fromColorScheme(ColorScheme cs) {
    final dark = cs.brightness == Brightness.dark;
    final stageBg = cs.surface;
    final panel = cs.surfaceContainer;
    final panelHigh = cs.surfaceContainerHigh;
    final border = cs.outlineVariant;
    final text = _ensureAA(_ensureAA(cs.onSurface, stageBg, 7.0), panelHigh, 7.0);
    final textMuted = _ensureAA(cs.onSurfaceVariant, panel, 4.5);

    // Harmonize low-chroma M3 secondary toward primary for Accent C
    final blendedSecondary = Color.lerp(cs.secondary, cs.primary, 0.56)!;
    final secHsl = HSLColor.fromColor(blendedSecondary);
    final rawAccentC = secHsl
        .withSaturation(math.max(0.48, secHsl.saturation))
        .toColor();

    // Keep hero & intro/outro dark even in light mode while deriving hue from primaryContainer
    final pcHsl = HSLColor.fromColor(cs.primaryContainer);
    final introBg = dark && cs.primaryContainer.computeLuminance() < 0.22
        ? cs.primaryContainer
        : pcHsl.withLightness(0.16).toColor();
    final heroBg = dark
        ? Color.lerp(cs.surface, cs.primaryContainer, 0.36)!
        : pcHsl.withSaturation(math.min(0.45, pcHsl.saturation)).withLightness(0.11).toColor();
    final heroBorder = pcHsl.withLightness(0.28).toColor();
    final heroBaseText = dark ? cs.onPrimaryContainer : cs.surface;
    final heroText = _ensureAA(heroBaseText, heroBg, 7.0);
    final heroMuted = _ensureAA(
      Color.lerp(heroText, heroBg, 0.26)!,
      heroBg,
      4.5,
    );

    final accentA = _ensureAA(_ensureAA(cs.primary, stageBg, 4.5), panelHigh, 4.5);
    final accentB = _ensureAA(_ensureAA(cs.tertiary, stageBg, 4.5), panelHigh, 4.5);
    final accentC = _ensureAA(_ensureAA(rawAccentC, stageBg, 4.5), panelHigh, 4.5);

    final heroAccentA = _ensureAA(
      HSLColor.fromColor(cs.primary).withLightness(0.74).toColor(),
      heroBg,
      4.5,
    );
    final heroAccentB = _ensureAA(
      HSLColor.fromColor(cs.tertiary).withLightness(0.74).toColor(),
      heroBg,
      4.5,
    );
    final heroAccentC = _ensureAA(
      HSLColor.fromColor(rawAccentC).withLightness(0.72).toColor(),
      heroBg,
      4.5,
    );

    return WrappedPalette(
      mode: WrappedColorMode.dynamic,
      isDark: dark,
      stageBg: stageBg,
      panel: panel,
      panelHigh: panelHigh,
      border: border,
      text: text,
      textMuted: textMuted,
      introBg: introBg,
      heroBg: heroBg,
      heroBorder: heroBorder,
      heroText: heroText,
      heroMuted: heroMuted,
      accentA: accentA,
      accentB: accentB,
      accentC: accentC,
      onAccentA: _pickOn(accentA),
      onAccentB: _pickOn(accentB),
      onAccentC: _pickOn(accentC),
      heroAccentA: heroAccentA,
      heroAccentB: heroAccentB,
      heroAccentC: heroAccentC,
    );
  }

  factory WrappedPalette.classic({required bool isDark}) {
    final stageBg = isDark ? const Color(0xFF101216) : const Color(0xFFF2F5FA);
    final panel = isDark ? const Color(0xFF171A20) : const Color(0xFFE7ECF5);
    final panelHigh = isDark ? const Color(0xFF1F242C) : const Color(0xFFFFFFFF);
    final border = isDark ? const Color(0xFF2C3442) : const Color(0xFFC7D1E3);
    final text = _ensureAA(
      isDark ? const Color(0xFFF2F6FB) : const Color(0xFF101622),
      panelHigh,
      7.0,
    );
    final textMuted = _ensureAA(
      isDark ? const Color(0xFFB8C2D1) : const Color(0xFF3D495E),
      panel,
      4.5,
    );

    const introBg = Color(0xFF083494);
    const heroBg = Color(0xFF0A0E1D);
    const heroBorder = Color(0xFF253156);
    const heroText = Color(0xFFF6F9FF);
    const heroMuted = Color(0xFFC1CDE6);

    final rawA = isDark ? const Color(0xFF48D2FF) : const Color(0xFF006994);
    final rawB = isDark ? const Color(0xFFB4F43C) : const Color(0xFF3A6B00);
    final rawC = isDark ? const Color(0xFFD64EF4) : const Color(0xFF9C16B8);

    final accentA = _ensureAA(_ensureAA(rawA, stageBg, 4.5), panelHigh, 4.5);
    final accentB = _ensureAA(_ensureAA(rawB, stageBg, 4.5), panelHigh, 4.5);
    final accentC = _ensureAA(_ensureAA(rawC, stageBg, 4.5), panelHigh, 4.5);

    return WrappedPalette(
      mode: WrappedColorMode.classic,
      isDark: isDark,
      stageBg: stageBg,
      panel: panel,
      panelHigh: panelHigh,
      border: border,
      text: text,
      textMuted: textMuted,
      introBg: introBg,
      heroBg: heroBg,
      heroBorder: heroBorder,
      heroText: heroText,
      heroMuted: heroMuted,
      accentA: accentA,
      accentB: accentB,
      accentC: accentC,
      onAccentA: _pickOn(accentA),
      onAccentB: _pickOn(accentB),
      onAccentC: _pickOn(accentC),
      heroAccentA: const Color(0xFF48D2FF),
      heroAccentB: const Color(0xFFB4F43C),
      heroAccentC: const Color(0xFFDF68FF),
    );
  }
}

double contrastRatio(Color fg, Color bg) {
  final l1 = fg.computeLuminance();
  final l2 = bg.computeLuminance();
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

Color _ensureAA(Color fg, Color bg, double minRatio) {
  if (contrastRatio(fg, bg) >= minRatio) return fg;
  final lighten = bg.computeLuminance() < 0.35;
  final hsl = HSLColor.fromColor(fg);
  var lo = lighten ? hsl.lightness : 0.03;
  var hi = lighten ? 0.98 : hsl.lightness;
  var best = hsl.withLightness(lighten ? 0.96 : 0.06).toColor();
  for (var i = 0; i < 16; i++) {
    final mid = (lo + hi) / 2;
    final candidate = hsl.withLightness(mid.clamp(0.0, 1.0)).toColor();
    if (contrastRatio(candidate, bg) >= minRatio) {
      best = candidate;
      if (lighten) {
        hi = mid;
      } else {
        lo = mid;
      }
    } else {
      if (lighten) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
  }
  return best;
}

Color _pickOn(Color bg) {
  const darkInk = Color(0xFF081018);
  const lightInk = Color(0xFFF7FAFC);
  return contrastRatio(darkInk, bg) >= contrastRatio(lightInk, bg)
      ? _ensureAA(darkInk, bg, 4.5)
      : _ensureAA(lightInk, bg, 4.5);
}
