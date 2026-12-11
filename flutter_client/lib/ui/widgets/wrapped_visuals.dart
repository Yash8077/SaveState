import 'dart:math' as math;
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

enum WrappedStageTheme { cobalt, glitch, dots, shards, waves, outro }

class WrappedBackdrop extends StatelessWidget {
  final WrappedStageTheme theme;
  final String? outroUrl;

  const WrappedBackdrop({
    super.key,
    required this.theme,
    this.outroUrl,
  });

  @override
  Widget build(BuildContext context) {
    switch (theme) {
      case WrappedStageTheme.cobalt:
        return Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0B40AD),
                    Color(0xFF083494),
                    Color(0xFF05236B),
                  ],
                ),
              ),
            ),
            CustomPaint(painter: _ScanlinePainter(opacity: 0.04)),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: 28,
                width: double.infinity,
                child: CustomPaint(painter: _BottomGlitchStripPainter()),
              ),
            ),
          ],
        );

      case WrappedStageTheme.glitch:
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF0A0C1D)),
            CustomPaint(painter: _GlitchBeamsPainter()),
            CustomPaint(painter: _ScanlinePainter(opacity: 0.055)),
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 54,
                width: double.infinity,
                child: CustomPaint(painter: _TopGlitchBarPainter()),
              ),
            ),
          ],
        );

      case WrappedStageTheme.shards:
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF121212)),
            CustomPaint(painter: _ShardsPainter()),
          ],
        );

      case WrappedStageTheme.waves:
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF121212)),
            CustomPaint(painter: _WavesPainter()),
          ],
        );

      case WrappedStageTheme.outro:
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF0A0C12)),
            if (outroUrl != null && outroUrl!.isNotEmpty)
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Opacity(
                  opacity: 0.55,
                  child: CachedNetworkImage(
                    imageUrl: outroUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.55),
                    Colors.black.withOpacity(0.35),
                    Colors.black.withOpacity(0.75),
                  ],
                ),
              ),
            ),
          ],
        );

      case WrappedStageTheme.dots:
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF121212)),
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 210,
                width: double.infinity,
                child: CustomPaint(painter: _DotCanopyPainter()),
              ),
            ),
          ],
        );
    }
  }
}

class _ScanlinePainter extends CustomPainter {
  final double opacity;
  _ScanlinePainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

class _BottomGlitchStripPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bands = [
      (0.0, 0.16, const Color(0xFF32D9FF), 0.9),
      (0.18, 0.36, const Color(0xFF6855FF), 0.75),
      (0.39, 0.58, const Color(0xFFD936F2), 0.85),
      (0.61, 0.80, const Color(0xFF32D9FF), 0.8),
      (0.83, 1.0, const Color(0xFFA8F542), 0.9),
    ];
    for (final (s, e, color, op) in bands) {
      canvas.drawRect(
        Rect.fromLTRB(
          size.width * s,
          size.height * 0.25,
          size.width * e,
          size.height,
        ),
        Paint()..color = color.withOpacity(op),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GlitchBeamsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.1),
        radius: 0.95,
        colors: [
          const Color(0xFF193AB2).withOpacity(0.55),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glow);

    canvas.save();
    canvas.translate(size.width * 0.12, 0);
    canvas.rotate(-0.42);
    canvas.drawRect(
      Rect.fromLTWH(0, -100, 170, size.height * 1.6),
      Paint()..color = const Color(0xFF1736B5).withOpacity(0.28),
    );
    canvas.drawRect(
      Rect.fromLTWH(230, -100, 140, size.height * 1.6),
      Paint()..color = const Color(0xFF234BE3).withOpacity(0.18),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopGlitchBarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 8, size.width * 0.28, 7),
      Paint()..color = const Color(0xFF45D9FF),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.16, 17, size.width * 0.34, 5),
      Paint()..color = const Color(0xFFD43DFF),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.62, 12, size.width * 0.24, 7),
      Paint()..color = const Color(0xFF45D9FF),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.78, 24, size.width * 0.22, 5),
      Paint()..color = const Color(0xFFB5F343),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DotCanopyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const step = 16.0;
    for (double y = 8; y < size.height; y += step) {
      final yFade = 1.0 - (y / size.height);
      for (double x = 8; x < size.width; x += step) {
        final dx = (x - size.width / 2) / (size.width * 0.55);
        final rFade = (1.0 - dx * dx).clamp(0.0, 1.0);
        final alpha = (0.24 * yFade * rFade).clamp(0.0, 0.28);
        if (alpha <= 0.01) continue;
        canvas.drawCircle(
          Offset(x, y),
          1.2,
          Paint()..color = Colors.white.withOpacity(alpha),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShardsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final polys = [
      (0.0, 0.22, 0.14, 120.0, 0.045),
      (0.18, 0.40, 0.30, 90.0, 0.028),
      (0.60, 0.80, 0.70, 110.0, 0.035),
      (0.78, 1.0, 0.92, 140.0, 0.05),
    ];
    for (final (x1, x2, x3, h, op) in polys) {
      final path = Path()
        ..moveTo(size.width * x1, 0)
        ..lineTo(size.width * x2, 0)
        ..lineTo(size.width * x3, h)
        ..close();
      canvas.drawPath(path, Paint()..color = Colors.white.withOpacity(op));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 7; i++) {
      paint.color = Colors.white.withOpacity(0.07);
      final path = Path()
        ..moveTo(-40 + i * 26.0, 0)
        ..quadraticBezierTo(
          size.width * 0.35 + i * 18.0,
          size.height * 0.34 + i * 22.0,
          size.width + 40,
          size.height * 0.16 + i * 26.0,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WrappedArtwork extends StatelessWidget {
  final String url;
  final String fallbackLabel;
  final BoxFit fit;

  const WrappedArtwork({
    super.key,
    required this.url,
    required this.fallbackLabel,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return _fallback();
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      placeholder: (_, __) => _fallback(),
      errorWidget: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D2D5C), Color(0xFF172038), Color(0xFF0F141F)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            fallbackLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class WrappedPieChart extends StatelessWidget {
  final int percent;
  final Color color;
  final double size;

  const WrappedPieChart({
    super.key,
    required this.percent,
    this.color = const Color(0xFF48D2FF),
    this.size = 90,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _PiePainter(percent: percent, color: color),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  final int percent;
  final Color color;
  _PiePainter({required this.percent, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.46;
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = Colors.white.withOpacity(0.56),
    );
    final clamped = percent.clamp(2, 100);
    final sweep = (clamped / 100.0) * math.pi * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      true,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.color != color;
}

class WrappedLevelStar extends StatelessWidget {
  final double size;

  const WrappedLevelStar({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _StarPainter()),
    );
  }
}

class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 0.46;
    final c = Offset(size.width / 2, size.height / 2);
    final outer = Path();
    for (var i = 0; i < 6; i++) {
      final a = -math.pi / 2 + i * (math.pi / 3);
      final p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        outer.moveTo(p.dx, p.dy);
      } else {
        outer.lineTo(p.dx, p.dy);
      }
    }
    outer.close();
    canvas.drawPath(outer, Paint()..color = const Color(0xFFD7B24C));
    canvas.drawPath(
      outer,
      Paint()
        ..color = const Color(0xFFF5DE8B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final inner = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * (math.pi / 5);
      final rad = i.isEven ? r * 0.65 : r * 0.30;
      final p = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      if (i == 0) {
        inner.moveTo(p.dx, p.dy);
      } else {
        inner.lineTo(p.dx, p.dy);
      }
    }
    inner.close();
    canvas.drawPath(inner, Paint()..color = const Color(0xFFFFF2B8));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WrappedControllerArt extends StatelessWidget {
  const WrappedControllerArt({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      height: 144,
      child: CustomPaint(painter: _ControllerPainter()),
    );
  }
}

class _ControllerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 280;
    final sy = size.height / 190;
    canvas.save();
    canvas.scale(sx, sy);

    final shell = Path()
      ..moveTo(55, 48)
      ..cubicTo(36, 52, 20, 112, 24, 152)
      ..cubicTo(27, 172, 52, 178, 67, 160)
      ..lineTo(92, 118)
      ..lineTo(188, 118)
      ..lineTo(213, 160)
      ..cubicTo(228, 178, 253, 172, 256, 152)
      ..cubicTo(260, 112, 244, 52, 225, 48)
      ..cubicTo(208, 42, 184, 42, 172, 50)
      ..lineTo(108, 50)
      ..cubicTo(96, 42, 72, 42, 55, 48)
      ..close();

    canvas.drawPath(
      shell,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF5F7FB), Color(0xFFC9D0DD)],
        ).createShader(const Rect.fromLTWH(20, 40, 240, 140)),
    );

    final core = Path()
      ..moveTo(88, 118)
      ..cubicTo(88, 94, 102, 82, 118, 82)
      ..lineTo(162, 82)
      ..cubicTo(178, 82, 192, 94, 192, 118)
      ..lineTo(184, 128)
      ..lineTo(96, 128)
      ..close();
    canvas.drawPath(core, Paint()..color = const Color(0xFF1A1E26));

    final pad = Path()
      ..moveTo(98, 44)
      ..lineTo(182, 44)
      ..lineTo(176, 80)
      ..lineTo(104, 80)
      ..close();
    canvas.drawPath(pad, Paint()..color = const Color(0xFFE7ECF4));
    canvas.drawPath(
      pad,
      Paint()
        ..color = const Color(0xFF48D2FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    final dpadPaint = Paint()..color = const Color(0xFFD5DCE7);
    for (final rect in [
      const Rect.fromLTWH(61, 64, 12, 12),
      const Rect.fromLTWH(61, 88, 12, 12),
      const Rect.fromLTWH(49, 76, 12, 12),
      const Rect.fromLTWH(73, 76, 12, 12),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        dpadPaint,
      );
    }

    final btnPaint = Paint()..color = const Color(0xFFDDE3EE);
    for (final pt in const [
      Offset(212, 68),
      Offset(212, 94),
      Offset(198, 81),
      Offset(226, 81),
    ]) {
      canvas.drawCircle(pt, 7, btnPaint);
    }

    for (final cx in [108.0, 172.0]) {
      canvas.drawCircle(
        Offset(cx, 108),
        15,
        Paint()..color = const Color(0xFF1B1F29),
      );
      canvas.drawCircle(
        Offset(cx, 108),
        10,
        Paint()..color = const Color(0xFF2A303F),
      );
    }
    canvas.drawCircle(
      const Offset(140, 107),
      6,
      Paint()..color = const Color(0xFF48D2FF).withOpacity(0.85),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WrappedMascotArt extends StatelessWidget {
  const WrappedMascotArt({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 164,
      height: 164,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF45D9FF).withOpacity(0.16),
            ),
          ),
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: const Color(0xFF45D9FF).withOpacity(0.4),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF193C8A),
                  Color(0xFF13224A),
                  Color(0xFF0B1024),
                ],
              ),
            ),
            child: const Icon(
              Icons.sports_esports_rounded,
              size: 64,
              color: Color(0xFF48D2FF),
            ),
          ),
          Positioned(
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF48D2FF),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'LIBRARY',
                style: TextStyle(
                  color: Color(0xFF041B30),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WrappedCarousel extends StatefulWidget {
  final int itemCount;
  final double itemWidth;
  final double height;
  final bool showProgressBar;
  final Color progressColor;
  final void Function(void Function(int index) scrollToIndex)? onReady;
  final IndexedWidgetBuilder itemBuilder;

  const WrappedCarousel({
    super.key,
    required this.itemCount,
    required this.itemWidth,
    required this.height,
    this.showProgressBar = false,
    this.progressColor = const Color(0xFF96CB4B),
    this.onReady,
    required this.itemBuilder,
  });

  @override
  State<WrappedCarousel> createState() => _WrappedCarouselState();
}

class _WrappedCarouselState extends State<WrappedCarousel> {
  final ScrollController _controller = ScrollController();
  double _progress = 0;
  static const _gap = 14.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    widget.onReady?.call(scrollToIndex);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (_controller.offset / max).clamp(0.0, 1.0);
    if ((next - _progress).abs() > 0.005 && mounted) {
      setState(() => _progress = next);
    }
  }

  void scrollToIndex(int index) {
    if (!_controller.hasClients) return;
    final clamped = index.clamp(0, widget.itemCount - 1);
    final stride = widget.itemWidth + _gap;
    final target = (clamped * stride)
        .clamp(0.0, _controller.position.maxScrollExtent);
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _step(int delta) {
    if (!_controller.hasClients) return;
    final stride = widget.itemWidth + _gap;
    final currentIdx = (_controller.offset / stride).round();
    final nextIdx = (currentIdx + delta + widget.itemCount) % widget.itemCount;
    scrollToIndex(nextIdx);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ListView.separated(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 44),
                itemCount: widget.itemCount,
                separatorBuilder: (_, __) => const SizedBox(width: _gap),
                itemBuilder: widget.itemBuilder,
              ),
              Positioned(
                left: 4,
                child: _circleChevron(
                  Icons.chevron_left_rounded,
                  () => _step(-1),
                ),
              ),
              Positioned(
                right: 4,
                child: _circleChevron(
                  Icons.chevron_right_rounded,
                  () => _step(1),
                ),
              ),
            ],
          ),
        ),
        if (widget.showProgressBar) ...[
          const SizedBox(height: 12),
          Container(
            width: 340,
            height: 5,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: _progress.clamp(0.12, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: widget.progressColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _circleChevron(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 22, color: const Color(0xFF121212)),
        ),
      ),
    );
  }
}
