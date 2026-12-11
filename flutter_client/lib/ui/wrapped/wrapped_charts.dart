import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'wrapped_motion.dart';
import 'wrapped_tokens.dart';

class WrappedSpringBar extends StatelessWidget {
  final double fraction;
  final bool active;
  final Color color;
  final Color trackColor;
  final bool vertical;
  final double thickness;
  final double? length;

  const WrappedSpringBar({
    super.key,
    required this.fraction,
    required this.active,
    required this.color,
    required this.trackColor,
    this.vertical = false,
    this.thickness = 12,
    this.length,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final target = active ? fraction.clamp(0.0, 1.0) : 0.0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: disabled ? target : 0, end: target),
      duration: disabled ? Duration.zero : WrappedMotionTokens.barGrow,
      curve: WrappedMotionTokens.overshootCurve,
      builder: (context, val, _) {
        final scaled = val.clamp(0.0, 1.06);
        return Container(
          width: vertical ? thickness : length,
          height: vertical ? length : thickness,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: vertical ? Alignment.bottomCenter : Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: vertical ? 1.0 : scaled,
            heightFactor: vertical ? scaled : 1.0,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );
      },
    );
  }
}

class WrappedPieRing extends StatelessWidget {
  final int percent;
  final bool active;
  final Color color;
  final Color trackColor;
  final Color textColor;
  final double size;

  const WrappedPieRing({
    super.key,
    required this.percent,
    required this.active,
    required this.color,
    required this.trackColor,
    required this.textColor,
    this.size = 86,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final target = active ? (percent.clamp(2, 100) / 100.0) : 0.0;

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: disabled ? target : 0, end: target),
        duration: disabled ? Duration.zero : WrappedMotionTokens.barGrow,
        curve: WrappedMotionTokens.overshootCurve,
        builder: (context, val, _) => Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _RingPainter(
                fraction: val.clamp(0.0, 1.0),
                color: color,
                trackColor: trackColor,
              ),
            ),
            Text(
              '$percent%',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color trackColor;

  const _RingPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Offset.zero & size;
    final deflated = rect.deflate(stroke / 2);
    canvas.drawArc(
      deflated,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      deflated,
      -math.pi / 2,
      math.pi * 2 * fraction,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
