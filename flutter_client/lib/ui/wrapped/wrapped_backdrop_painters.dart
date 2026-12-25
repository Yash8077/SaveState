import 'package:flutter/material.dart';

class WrappedScanlinePainter extends CustomPainter {
  final Color color;
  const WrappedScanlinePainter({required this.color});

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
  bool shouldRepaint(covariant WrappedScanlinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class WrappedBottomGlitchStripPainter extends CustomPainter {
  final Color a;
  final Color b;
  final Color c;
  const WrappedBottomGlitchStripPainter({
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
  bool shouldRepaint(covariant WrappedBottomGlitchStripPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c;
}

class WrappedGlitchBeamsPainter extends CustomPainter {
  final Color a;
  final Color c;
  const WrappedGlitchBeamsPainter({required this.a, required this.c});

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
      Rect.fromLTWH(
        size.width * 0.45,
        size.height * 0.25,
        size.width * 0.28,
        120,
      ),
      Paint()..color = c.withValues(alpha: 0.09),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WrappedGlitchBeamsPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.c != c;
}

class WrappedDotCanopyPainter extends CustomPainter {
  final Color color;
  final double baseOpacity;
  const WrappedDotCanopyPainter({
    required this.color,
    required this.baseOpacity,
  });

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
  bool shouldRepaint(covariant WrappedDotCanopyPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.baseOpacity != baseOpacity;
}

class WrappedShardsPainter extends CustomPainter {
  final Color a;
  final Color b;
  final Color c;
  const WrappedShardsPainter({
    required this.a,
    required this.b,
    required this.c,
  });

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
  bool shouldRepaint(covariant WrappedShardsPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c;
}

class WrappedWavesPainter extends CustomPainter {
  final Color a;
  final Color b;
  const WrappedWavesPainter({required this.a, required this.b});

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
  bool shouldRepaint(covariant WrappedWavesPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b;
}
