import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'wrapped_motion.dart';
import 'wrapped_tokens.dart';

class WrappedSpringBar extends StatefulWidget {
  final double fraction;
  final bool active;
  final String resetToken;
  final Color color;
  final Color trackColor;
  final bool vertical;
  final double thickness;
  final double? length;

  const WrappedSpringBar({
    super.key,
    required this.fraction,
    required this.active,
    this.resetToken = '',
    required this.color,
    required this.trackColor,
    this.vertical = false,
    this.thickness = 12,
    this.length,
  });

  @override
  State<WrappedSpringBar> createState() => _WrappedSpringBarState();
}

class _WrappedSpringBarState extends State<WrappedSpringBar> {
  bool _latched = false;

  @override
  void initState() {
    super.initState();
    _latched = widget.active;
  }

  @override
  void didUpdateWidget(covariant WrappedSpringBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) {
      _latched = widget.active;
    } else if (widget.active && !_latched) {
      _latched = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final goal = widget.fraction.clamp(0.06, 1.0);
    final target = _latched ? goal : 0.14;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: disabled ? goal : 0.14, end: target),
      duration: disabled ? Duration.zero : WrappedMotionTokens.barGrow,
      curve: WrappedMotionTokens.overshootCurve,
      builder: (context, val, _) {
        final scaled = val.clamp(0.06, 1.06);
        return Container(
          width: widget.vertical ? widget.thickness : widget.length,
          height: widget.vertical ? widget.length : widget.thickness,
          decoration: BoxDecoration(
            color: widget.trackColor,
            borderRadius: BorderRadius.circular(4),
          ),
          alignment:
              widget.vertical ? Alignment.bottomCenter : Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: widget.vertical ? 1.0 : scaled,
            heightFactor: widget.vertical ? scaled : 1.0,
            child: Container(
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );
      },
    );
  }
}

class WrappedPieRing extends StatefulWidget {
  final int percent;
  final bool active;
  final String resetToken;
  final Color color;
  final Color trackColor;
  final Color textColor;
  final double size;

  const WrappedPieRing({
    super.key,
    required this.percent,
    required this.active,
    this.resetToken = '',
    required this.color,
    required this.trackColor,
    required this.textColor,
    this.size = 86,
  });

  @override
  State<WrappedPieRing> createState() => _WrappedPieRingState();
}

class _WrappedPieRingState extends State<WrappedPieRing> {
  bool _latched = false;

  @override
  void initState() {
    super.initState();
    _latched = widget.active;
  }

  @override
  void didUpdateWidget(covariant WrappedPieRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) {
      _latched = widget.active;
    } else if (widget.active && !_latched) {
      _latched = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final goal = widget.percent.clamp(2, 100) / 100.0;
    final target = _latched ? goal : 0.14;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: disabled ? goal : 0.14, end: target),
        duration: disabled ? Duration.zero : WrappedMotionTokens.barGrow,
        curve: WrappedMotionTokens.overshootCurve,
        builder: (context, val, _) => Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(widget.size),
              painter: _RingPainter(
                fraction: val.clamp(0.0, 1.0),
                color: widget.color,
                trackColor: widget.trackColor,
                strokeWidth: widget.size <= 64 ? 5.0 : 10.0,
              ),
            ),
            Text(
              '${widget.percent}%',
              style: TextStyle(
                color: widget.textColor,
                fontSize: widget.size <= 64 ? 11 : 16,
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
  final double strokeWidth;

  const _RingPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
    this.strokeWidth = 10.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = strokeWidth;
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
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
