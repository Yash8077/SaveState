import 'package:flutter/material.dart';

import '../../state/theme_controller.dart';
import 'wrapped_backdrop_painters.dart';
import 'wrapped_palette.dart';
import 'wrapped_ps_symbols.dart';

enum WrappedStageTheme { cobalt, glitch, dots, shards, waves, outro }

bool isHeroStageTheme(WrappedStageTheme theme) =>
    theme == WrappedStageTheme.cobalt ||
    theme == WrappedStageTheme.glitch ||
    theme == WrappedStageTheme.outro;

class WrappedBackdrop extends StatelessWidget {
  final WrappedStageTheme theme;
  final WrappedPalette palette;
  final Color? heroAccent;

  const WrappedBackdrop({
    super.key,
    required this.theme,
    required this.palette,
    this.heroAccent,
  });

  @override
  Widget build(BuildContext context) {
    final onHero = isHeroStageTheme(theme);
    final accentPrimary = heroAccent ?? palette.heroAccentA;
    final isClassic = palette.mode == WrappedColorMode.classic;
    final Widget child;
    switch (theme) {
      case WrappedStageTheme.cobalt:
        child = Stack(
          key: ValueKey('cobalt-${palette.mode.name}-${accentPrimary.hashCode}'),
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isClassic
                      ? const [
                          Color(0xFF0079DB),
                          Color(0xFF004BAA),
                          Color(0xFF00287C),
                          Color(0xFF001460),
                        ]
                      : [
                          Color.lerp(palette.introBg, accentPrimary, 0.42)!,
                          palette.introBg,
                          Color.lerp(palette.heroBg, Colors.black, 0.12)!,
                        ],
                ),
              ),
            ),
            WrappedPsSymbols(palette: palette, opacity: 1.0),
          ],
        );

      case WrappedStageTheme.glitch:
        child = Stack(
          key: ValueKey('glitch-${palette.mode.name}-${accentPrimary.hashCode}'),
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.2, -0.3),
                  radius: 1.05,
                  colors: isClassic
                      ? [
                          Color.lerp(const Color(0xFF005FBF), const Color(0xFF001460), 0.55)!,
                          const Color(0xFF050B24),
                        ]
                      : [
                          Color.lerp(palette.heroBg, accentPrimary, 0.26)!,
                          palette.heroBg,
                        ],
                ),
              ),
            ),
            WrappedPsSymbols(palette: palette, opacity: 0.55),
          ],
        );

      case WrappedStageTheme.shards:
        child = Stack(
          key: const ValueKey('shards'),
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.stageBg),
            CustomPaint(
              painter: WrappedShardsPainter(
                a: palette.accentA.withValues(alpha: 0.16),
                b: palette.accentB.withValues(alpha: 0.2),
                c: palette.accentC.withValues(alpha: 0.16),
              ),
            ),
          ],
        );

      case WrappedStageTheme.waves:
        child = Stack(
          key: const ValueKey('waves'),
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.stageBg),
            CustomPaint(
              painter: WrappedWavesPainter(
                a: palette.accentA.withValues(alpha: 0.16),
                b: palette.accentB.withValues(alpha: 0.14),
              ),
            ),
          ],
        );

      case WrappedStageTheme.outro:
        child = Stack(
          key: ValueKey('outro-${palette.mode.name}-${accentPrimary.hashCode}'),
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isClassic
                      ? const [
                          Color(0xFF0079DB),
                          Color(0xFF004BAA),
                          Color(0xFF00287C),
                          Color(0xFF001460),
                        ]
                      : [
                          Color.lerp(palette.introBg, palette.heroAccentB, 0.24)!,
                          palette.introBg,
                          palette.heroBg,
                        ],
                ),
              ),
            ),
            WrappedPsSymbols(palette: palette, opacity: 0.8),
          ],
        );

      case WrappedStageTheme.dots:
        child = Stack(
          key: const ValueKey('dots'),
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.stageBg),
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 190,
                width: double.infinity,
                child: CustomPaint(
                  painter: WrappedDotCanopyPainter(
                    color: onHero ? palette.heroText : palette.text,
                    baseOpacity: 0.16,
                  ),
                ),
              ),
            ),
          ],
        );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      child: child,
    );
  }
}

class WrappedSlideFrame extends StatelessWidget {
  final String semanticLabel;
  final WrappedStageTheme theme;
  final WrappedPalette palette;
  final Color? heroAccent;
  final Widget child;

  const WrappedSlideFrame({
    super.key,
    required this.semanticLabel,
    required this.theme,
    required this.palette,
    this.heroAccent,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Stack(
        fit: StackFit.expand,
        children: [
          WrappedBackdrop(
            theme: theme,
            palette: palette,
            heroAccent: heroAccent,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= 660 &&
                    constraints.maxWidth > constraints.maxHeight;
                final desktop = constraints.maxWidth >= 900;
                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      desktop ? 48 : (isWide ? 40 : 16),
                      isWide ? 64 : 84,
                      desktop ? 72 : (isWide ? 72 : 16),
                      28,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: desktop ? 1320 : 920),
                      child: child,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
