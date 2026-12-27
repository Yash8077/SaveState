import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'wrapped_motion.dart';
import 'wrapped_palette.dart';
import 'wrapped_tokens.dart';

class WrappedScanlineWipe extends StatelessWidget {
  final ValueListenable<double> scrollProgress;
  final int glitchPattern;
  final WrappedPalette palette;
  final bool onHero;

  const WrappedScanlineWipe({
    super.key,
    required this.scrollProgress,
    required this.glitchPattern,
    required this.palette,
    required this.onHero,
  });

  @override
  Widget build(BuildContext context) {
    if (wrappedAnimationsDisabled(context)) return const SizedBox.shrink();

    final a = onHero ? palette.heroAccentA : palette.accentA;
    final b = onHero ? palette.heroAccentB : palette.accentB;
    final c = onHero ? palette.heroAccentC : palette.accentC;

    return IgnorePointer(
      child: ValueListenableBuilder<double>(
        valueListenable: scrollProgress,
        builder: (context, progress, _) {
          if (progress <= 0.015 || progress >= 0.985) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            size: Size.infinite,
            painter: _WipePainter(
              progress: progress,
              pattern: glitchPattern,
              a: a,
              b: b,
              c: c,
            ),
          );
        },
      ),
    );
  }
}

class _WipePainter extends CustomPainter {
  final double progress;
  final int pattern;
  final Color a;
  final Color b;
  final Color c;

  const _WipePainter({
    required this.progress,
    required this.pattern,
    required this.a,
    required this.b,
    required this.c,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final intensity = math.sin(progress * math.pi).clamp(0.0, 1.0);
    if (intensity <= 0.01) return;
    final split = WrappedMotionTokens.wipeRgbSplitPx;

    final bands = pattern == 1
        ? const [(0.14, 0.12, -1), (0.42, 0.18, 1), (0.74, 0.10, -1)]
        : pattern == 2
            ? const [(0.22, 0.16, 1), (0.54, 0.14, -1), (0.82, 0.08, 1)]
            : const [(0.10, 0.15, 1), (0.48, 0.12, -1), (0.68, 0.14, 1)];

    for (final (topFrac, hFrac, dir) in bands) {
      final dx = dir * size.width * ((progress - 0.5) * 1.15);
      final top = size.height * topFrac;
      final height = size.height * hFrac;

      canvas.drawRect(
        Rect.fromLTWH(dx - split, top, size.width, height),
        Paint()..color = a.withValues(alpha: 0.70 * intensity),
      );
      canvas.drawRect(
        Rect.fromLTWH(dx, top, size.width, height),
        Paint()..color = b.withValues(alpha: 0.74 * intensity),
      );
      canvas.drawRect(
        Rect.fromLTWH(dx + split, top, size.width, height),
        Paint()..color = c.withValues(alpha: 0.70 * intensity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WipePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pattern != pattern;
}
