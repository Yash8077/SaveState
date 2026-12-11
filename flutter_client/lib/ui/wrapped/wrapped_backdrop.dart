import 'package:flutter/material.dart';

import 'wrapped_palette.dart';

enum WrappedStageTheme { cobalt, glitch, dots, shards, waves, outro }

bool isHeroStageTheme(WrappedStageTheme theme) =>
    theme == WrappedStageTheme.cobalt ||
    theme == WrappedStageTheme.glitch ||
    theme == WrappedStageTheme.outro;

class WrappedBackdrop extends StatelessWidget {
  final WrappedStageTheme theme;
  final WrappedPalette palette;

  const WrappedBackdrop({
    super.key,
    required this.theme,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final onHero = isHeroStageTheme(theme);
    switch (theme) {
      case WrappedStageTheme.cobalt:
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.45),
                  radius: 1.05,
                  colors: [
                    Color.lerp(palette.introBg, palette.heroAccentA, 0.22)!,
                    palette.introBg,
                  ],
                ),
              ),
            ),
            CustomPaint(
              painter: _ScanlinePainter(
                color: palette.heroText.withValues(alpha: 0.05),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: 22,
                width: double.infinity,
                child: CustomPaint(
                  painter: _BottomGlitchStripPainter(
                    a: palette.heroAccentA,
                    b: palette.heroAccentB,
                    c: palette.heroAccentC,
                  ),
                ),
              ),
            ),
          ],
        );

      case WrappedStageTheme.glitch:
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.heroBg),
            CustomPaint(
              painter: _GlitchBeamsPainter(
                a: palette.heroAccentA,
                c: palette.heroAccentC,
              ),
            ),
            CustomPaint(
              painter: _ScanlinePainter(
                color: palette.heroText.withValues(alpha: 0.06),
              ),
            ),
          ],
        );

      case WrappedStageTheme.shards:
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.stageBg),
            CustomPaint(
              painter: _ShardsPainter(
                a: palette.accentA.withValues(alpha: 0.16),
                b: palette.accentB.withValues(alpha: 0.2),
                c: palette.accentC.withValues(alpha: 0.16),
              ),
            ),
          ],
        );

      case WrappedStageTheme.waves:
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.stageBg),
            CustomPaint(
              painter: _WavesPainter(
                a: palette.accentA.withValues(alpha: 0.16),
                b: palette.accentB.withValues(alpha: 0.14),
              ),
            ),
          ],
        );

      case WrappedStageTheme.outro:
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.25),
                  radius: 1.0,
                  colors: [
                    Color.lerp(palette.introBg, palette.heroAccentB, 0.18)!,
                    palette.heroBg,
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 190,
                width: double.infinity,
              child: CustomPaint(
                painter: _DotCanopyPainter(
                  color: palette.heroText,
                  baseOpacity: 0.2,
                ),
              ),
              ),
            ),
          ],
        );

      case WrappedStageTheme.dots:
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.stageBg),
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 190,
                width: double.infinity,
              child: CustomPaint(
                painter: _DotCanopyPainter(
                  color: onHero ? palette.heroText : palette.text,
                  baseOpacity: 0.16,
                ),
              ),
              ),
            ),
          ],
        );
    }
  }
}

class _ScanlinePainter extends CustomPainter {
  final Color color;
  const _ScanlinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _BottomGlitchStripPainter extends CustomPainter {
  final Color a;
  final Color b;
  final Color c;
  const _BottomGlitchStripPainter({
    required this.a,
    required this.b,
    required this.c,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bands = [
      (0.0, 0.2, a, 0.85),
      (0.22, 0.42, c, 0.78),
      (0.45, 0.68, b, 0.85),
      (0.71, 1.0, a, 0.8),
    ];
    for (final (s, e, color, op) in bands) {
      canvas.drawRect(
        Rect.fromLTRB(
          size.width * s,
          size.height * 0.25,
          size.width * e,
          size.height,
        ),
        Paint()..color = color.withValues(alpha: op),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BottomGlitchStripPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c;
}

class _GlitchBeamsPainter extends CustomPainter {
  final Color a;
  final Color c;
  const _GlitchBeamsPainter({required this.a, required this.c});

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.15),
        radius: 0.9,
        colors: [a.withValues(alpha: 0.34), a.withValues(alpha: 0)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glow);

    canvas.save();
    canvas.translate(size.width * 0.14, 0);
    canvas.skew(-0.22, 0);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * 0.36, size.height),
      Paint()..color = a.withValues(alpha: 0.08),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.45, size.height * 0.25, size.width * 0.28, 120),
      Paint()..color = c.withValues(alpha: 0.09),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlitchBeamsPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.c != c;
}

class _DotCanopyPainter extends CustomPainter {
  final Color color;
  final double baseOpacity;
  const _DotCanopyPainter({required this.color, required this.baseOpacity});

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 16.0;
    for (double y = 8; y < size.height; y += gap) {
      final t = 1 - (y / size.height);
      final paint = Paint()
        ..color = color.withValues(alpha: (t * baseOpacity).clamp(0.0, 1.0));
      for (double x = 8; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotCanopyPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.baseOpacity != baseOpacity;
}

class _ShardsPainter extends CustomPainter {
  final Color a;
  final Color b;
  final Color c;
  const _ShardsPainter({required this.a, required this.b, required this.c});

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.18, 0)
      ..lineTo(size.width * 0.07, 110)
      ..close();
    final p2 = Path()
      ..moveTo(size.width * 0.28, 0)
      ..lineTo(size.width * 0.46, 0)
      ..lineTo(size.width * 0.38, 128)
      ..close();
    final p3 = Path()
      ..moveTo(size.width * 0.78, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.89, 118)
      ..close();
    canvas.drawPath(p1, Paint()..color = b);
    canvas.drawPath(p2, Paint()..color = a);
    canvas.drawPath(p3, Paint()..color = c);
  }

  @override
  bool shouldRepaint(covariant _ShardsPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c;
}

class _WavesPainter extends CustomPainter {
  final Color a;
  final Color b;
  const _WavesPainter({required this.a, required this.b});

  @override
  void paint(Canvas canvas, Size size) {
    for (var row = 0; row < 5; row++) {
      final y = size.height * (0.14 + row * 0.17);
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(
          size.width * 0.25,
          y - 38,
          size.width * 0.55,
          y + 38,
          size.width,
          y - 16,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = row.isEven ? a : b
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavesPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b;
}

class WrappedSlideFrame extends StatelessWidget {
  final String semanticLabel;
  final WrappedStageTheme theme;
  final WrappedPalette palette;
  final Widget child;

  const WrappedSlideFrame({
    super.key,
    required this.semanticLabel,
    required this.theme,
    required this.palette,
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
          WrappedBackdrop(theme: theme, palette: palette),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= 660 && constraints.maxWidth > constraints.maxHeight;
                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      isWide ? 40 : 16,
                      isWide ? 64 : 84,
                      isWide ? 72 : 16,
                      28,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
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
