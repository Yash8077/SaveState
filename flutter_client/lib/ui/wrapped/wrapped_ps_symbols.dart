import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../state/theme_controller.dart';
import 'wrapped_motion.dart';
import 'wrapped_palette.dart';

enum WrappedPsSymbolsVariant { full, bokeh }

enum _PsShape { circle, cross, square, triangle }

class _PsSymbolSpec {
  final _PsShape shape;
  final double xPct;
  final double yPct;
  final double sizeVmin;
  final double dxVw;
  final double dyVh;
  final double r0Deg;
  final double r1Deg;
  final double s0;
  final double s1;
  final double peak;
  final double blurVmin;
  final double durS;
  final double delayS;

  const _PsSymbolSpec(
    this.shape,
    this.xPct,
    this.yPct,
    this.sizeVmin,
    this.dxVw,
    this.dyVh,
    this.r0Deg,
    this.r1Deg,
    this.s0,
    this.s1,
    this.peak,
    this.blurVmin,
    this.durS,
    this.delayS,
  );
}

// Mirrors src/components/wrapped/wrapped-ps-symbols.tsx 1:1.
const List<_PsSymbolSpec> _psSymbols = [
  _PsSymbolSpec(_PsShape.circle, 30.4, 64.0, 2.25, -15.3, -10.5, 19, 123, 0.98, 1.02, 0.36, 0.14, 20.6, -0.2),
  _PsSymbolSpec(_PsShape.cross, 40.0, 20.8, 3.1, 20.7, 7.1, 17, 106, 0.79, 1.08, 0.75, 0.05, 21.7, -0.3),
  _PsSymbolSpec(_PsShape.cross, 72.5, 38.7, 3.01, -2.6, 10.9, 13, -97, 1.09, 0.78, 0.64, 0.06, 14.3, -0.4),
  _PsSymbolSpec(_PsShape.square, 67.0, 54.6, 4.46, 13.8, 2.9, -1, 69, 0.92, 0.94, 0.82, 0.14, 16.6, -1.3),
  _PsSymbolSpec(_PsShape.circle, 31.1, 6.7, 2.64, 15.0, -0.2, 41, -67, 1.05, 1.06, 0.45, 0.14, 21.7, -1.8),
  _PsSymbolSpec(_PsShape.square, 47.5, 88.7, 3.01, -17.9, -5.5, -9, -98, 0.97, 0.97, 0.7, 0.04, 22.6, -1.8),
  _PsSymbolSpec(_PsShape.circle, 7.1, 25.9, 3.07, -9.8, 10.4, 31, -46, 0.89, 1.14, 0.67, 0.05, 25.3, -2.1),
  _PsSymbolSpec(_PsShape.square, 43.2, 5.1, 4.23, 7.0, 14.4, 12, 73, 0.99, 0.95, 0.82, 0.11, 16.0, -2.2),
  _PsSymbolSpec(_PsShape.triangle, 57.2, 10.6, 2.28, -6.9, 17.4, -40, 29, 0.88, 1.16, 0.45, 0.12, 17.7, -2.1),
  _PsSymbolSpec(_PsShape.cross, 19.8, 93.7, 2.98, -14.0, -11.6, 15, -44, 0.84, 1.14, 0.62, 0.05, 24.6, -3.4),
  _PsSymbolSpec(_PsShape.square, 87.7, 36.9, 2.82, 7.8, 11.1, 4, -52, 1.0, 1.01, 0.64, 0.05, 18.8, -3.6),
  _PsSymbolSpec(_PsShape.cross, 17.7, 10.0, 3.9, 8.5, -12.4, -30, 78, 0.86, 1.07, 0.69, 0.1, 15.2, -2.6),
  _PsSymbolSpec(_PsShape.cross, 89.7, 49.7, 2.25, -12.5, 2.9, 29, 130, 0.91, 0.88, 0.47, 0.13, 16.7, -3.5),
  _PsSymbolSpec(_PsShape.circle, 83.2, 67.6, 2.96, -12.9, 0.9, 33, 83, 0.88, 1.13, 0.72, 0.06, 14.8, -3.3),
  _PsSymbolSpec(_PsShape.square, 68.1, 25.2, 2.88, 15.2, -12.7, -38, 35, 0.99, 0.98, 0.79, 0.04, 23.2, -6.2),
  _PsSymbolSpec(_PsShape.cross, 40.6, 50.4, 3.9, 13.4, -4.0, -22, 74, 1.14, 0.8, 0.69, 0.12, 15.3, -4.1),
  _PsSymbolSpec(_PsShape.triangle, 60.4, 33.3, 2.46, 13.4, 12.5, -25, 85, 0.77, 1.2, 0.45, 0.13, 14.1, -4.3),
  _PsSymbolSpec(_PsShape.cross, 41.3, 78.8, 3.28, 13.1, 5.4, -39, 69, 0.87, 1.21, 0.67, 0.05, 15.1, -4.3),
  _PsSymbolSpec(_PsShape.cross, 21.7, 65.6, 3.47, -8.9, -11.7, 29, 96, 1.17, 0.81, 0.68, 0.06, 25.2, -8.0),
  _PsSymbolSpec(_PsShape.triangle, 57.7, 65.9, 4.21, 14.3, -15.1, -6, -77, 0.99, 0.97, 0.78, 0.15, 23.5, -7.5),
  _PsSymbolSpec(_PsShape.square, 18.3, 25.4, 2.52, -9.1, 15.6, -13, 96, 1.18, 0.88, 0.37, 0.15, 19.3, -6.8),
  _PsSymbolSpec(_PsShape.triangle, 8.8, 67.1, 3.04, 19.5, 1.2, 0, 60, 0.77, 1.11, 0.76, 0.04, 22.2, -8.4),
  _PsSymbolSpec(_PsShape.square, 94.8, 6.4, 3.17, 17.3, -9.1, 37, -42, 0.86, 1.11, 0.72, 0.05, 17.1, -7.1),
  _PsSymbolSpec(_PsShape.square, 93.3, 66.5, 4.5, -14.5, -0.8, -34, 69, 1.17, 0.91, 0.66, 0.11, 25.1, -10.6),
  _PsSymbolSpec(_PsShape.circle, 56.6, 74.2, 2.42, -13.2, 9.2, -21, -102, 0.82, 1.12, 0.43, 0.15, 16.1, -7.1),
  _PsSymbolSpec(_PsShape.circle, 34.7, 38.6, 3.08, -9.6, -16.8, -22, -79, 0.99, 0.99, 0.77, 0.04, 21.0, -9.3),
  _PsSymbolSpec(_PsShape.square, 16.0, 77.7, 3.21, -1.3, -13.6, -3, -85, 1.06, 0.79, 0.77, 0.04, 24.6, -10.9),
  _PsSymbolSpec(_PsShape.circle, 10.4, 49.8, 4.37, 14.1, 2.2, -30, 21, 1.0, 0.99, 0.73, 0.12, 22.5, -11.2),
  _PsSymbolSpec(_PsShape.triangle, 80.6, 49.8, 2.54, 1.8, -18.0, -19, -72, 1.11, 0.83, 0.44, 0.11, 18.7, -9.0),
  _PsSymbolSpec(_PsShape.circle, 77.0, 5.0, 3.48, -23.1, -5.0, 32, 91, 0.97, 1.02, 0.74, 0.05, 17.1, -8.6),
  _PsSymbolSpec(_PsShape.triangle, 80.3, 23.4, 3.35, -18.9, 7.6, -6, -91, 0.79, 1.14, 0.63, 0.04, 16.5, -9.1),
  _PsSymbolSpec(_PsShape.square, 70.6, 75.2, 4.18, -14.2, -6.3, 36, 145, 1.2, 0.9, 0.7, 0.11, 26.6, -14.6),
  _PsSymbolSpec(_PsShape.square, 89.5, 88.9, 2.65, 17.7, 9.3, -2, -90, 1.06, 0.87, 0.43, 0.12, 19.0, -11.3),
  _PsSymbolSpec(_PsShape.cross, 18.7, 41.3, 2.93, 2.2, 10.4, 25, 88, 0.88, 1.16, 0.67, 0.05, 21.2, -12.6),
  _PsSymbolSpec(_PsShape.square, 43.7, 61.4, 3.36, -7.3, 10.5, -15, -84, 1.07, 0.86, 0.73, 0.04, 25.1, -14.9),
  _PsSymbolSpec(_PsShape.circle, 55.1, 20.1, 4.13, 2.1, -11.8, 3, -94, 0.83, 1.17, 0.83, 0.1, 25.0, -16.0),
  _PsSymbolSpec(_PsShape.cross, 92.3, 22.5, 2.33, 10.9, 12.2, -31, -100, 1.07, 0.82, 0.41, 0.14, 15.0, -9.4),
  _PsSymbolSpec(_PsShape.triangle, 78.9, 80.3, 3.27, 17.2, -11.8, 34, 85, 1.1, 0.79, 0.7, 0.03, 14.3, -9.2),
  _PsSymbolSpec(_PsShape.triangle, 31.7, 75.7, 3.36, 6.6, 16.9, 6, 112, 1.15, 0.78, 0.6, 0.05, 16.9, -11.7),
  _PsSymbolSpec(_PsShape.circle, 59.3, 54.1, 4.36, 13.7, 9.0, -36, 45, 1.14, 0.82, 0.82, 0.11, 16.6, -11.5),
  _PsSymbolSpec(_PsShape.triangle, 29.8, 50.5, 2.61, 19.2, -3.7, 40, -44, 1.09, 0.76, 0.45, 0.12, 24.9, -17.8),
  _PsSymbolSpec(_PsShape.triangle, 5.9, 6.0, 3.26, 14.2, -1.8, 3, 104, 1.07, 0.88, 0.63, 0.05, 15.6, -11.7),
  _PsSymbolSpec(_PsShape.circle, 79.1, 94.6, 3.15, -23.6, -3.2, -34, -138, 0.77, 1.11, 0.8, 0.06, 14.4, -10.6),
  _PsSymbolSpec(_PsShape.triangle, 59.5, 87.9, 4.47, -4.8, -18.2, -7, 69, 1.17, 0.88, 0.72, 0.14, 25.6, -19.5),
  _PsSymbolSpec(_PsShape.cross, 70.9, 63.3, 2.29, -10.3, -10.6, -28, 68, 1.14, 0.83, 0.36, 0.12, 21.2, -16.4),
  _PsSymbolSpec(_PsShape.circle, 76.7, 32.0, 3.48, -3.3, -9.6, -37, -137, 1.16, 0.84, 0.64, 0.05, 19.6, -16.0),
  _PsSymbolSpec(_PsShape.cross, 66.9, 86.2, 3.21, 0.8, 17.6, 42, 136, 1.09, 0.91, 0.62, 0.05, 13.6, -11.1),
  _PsSymbolSpec(_PsShape.circle, 4.7, 78.8, 4.13, 14.6, -6.0, 14, -36, 0.96, 0.95, 0.72, 0.14, 16.2, -13.6),
  _PsSymbolSpec(_PsShape.circle, 30.1, 92.5, 2.69, 6.1, -16.2, 31, 98, 0.98, 1.0, 0.43, 0.13, 26.1, -22.1),
  _PsSymbolSpec(_PsShape.square, 44.9, 31.6, 2.81, -20.2, 6.3, -43, 31, 1.14, 0.89, 0.64, 0.04, 21.9, -19.5),
  _PsSymbolSpec(_PsShape.triangle, 29.8, 23.4, 3.11, -1.6, 14.2, 19, 96, 0.95, 0.99, 0.66, 0.04, 15.3, -13.6),
  _PsSymbolSpec(_PsShape.triangle, 9.7, 91.2, 4.08, -18.7, 2.3, -42, 33, 0.83, 1.06, 0.68, 0.15, 24.8, -22.0),
  _PsSymbolSpec(_PsShape.triangle, 11.3, 32.5, 2.58, 6.3, -11.5, 5, -51, 0.96, 0.95, 0.44, 0.12, 15.6, -14.3),
  _PsSymbolSpec(_PsShape.cross, 63.9, 3.8, 3.03, -19.7, 10.6, 24, 94, 1.05, 1.0, 0.73, 0.03, 13.8, -13.0),
  _PsSymbolSpec(_PsShape.cross, 94.7, 75.5, 3.29, -17.7, -10.2, -39, -137, 0.9, 1.14, 0.69, 0.06, 22.9, -22.5),
  _PsSymbolSpec(_PsShape.square, 19.3, 49.0, 3.98, -14.4, 11.9, -27, 57, 1.08, 0.92, 0.8, 0.12, 13.4, 0.0),
];

const double _spritePx = 128.0;
const double _spriteSymbolSide = 68.0;
const Rect _spriteSrc = Rect.fromLTWH(0, 0, _spritePx, _spritePx);

/// Pre-baked white-tinted Gaussian sprites so all 56 animated symbols draw via
/// textured quads with ZERO per-frame MaskFilter.blur GPU passes (60/120fps).
class _SpriteAtlas {
  final Map<_PsShape, ui.Image> full;
  final Map<_PsShape, ui.Image> bokeh;

  _SpriteAtlas(this.full, this.bokeh);

  static _SpriteAtlas? _instance;
  static Future<_SpriteAtlas>? _pending;

  static Future<_SpriteAtlas> ensure() {
    if (_instance != null) return Future.value(_instance!);
    return _pending ??= _build().then((atlas) {
      _instance = atlas;
      return atlas;
    });
  }

  static _SpriteAtlas? get cached => _instance;

  static Future<_SpriteAtlas> _build() async {
    final full = <_PsShape, ui.Image>{};
    final bokeh = <_PsShape, ui.Image>{};
    for (final shape in _PsShape.values) {
      full[shape] = await _bakeShape(shape, isBokeh: false);
      bokeh[shape] = await _bakeShape(shape, isBokeh: true);
    }
    return _SpriteAtlas(full, bokeh);
  }

  static Future<ui.Image> _bakeShape(
    _PsShape shape, {
    required bool isBokeh,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const side = _spriteSymbolSide;
    canvas.translate(_spritePx / 2, _spritePx / 2);

    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: isBokeh ? 0.55 : 0.36)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isBokeh ? 11.0 : 6.0);
    final crispPaint = Paint()..color = Colors.white;
    if (isBokeh) {
      crispPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.4);
    }

    switch (shape) {
      case _PsShape.circle:
        final r = side * 0.43;
        final stroke = side * 0.145;
        canvas.drawCircle(
          Offset.zero,
          r,
          glowPaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke * 1.25,
        );
        canvas.drawCircle(
          Offset.zero,
          r,
          crispPaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke,
        );
        break;
      case _PsShape.square:
        final rect = Rect.fromCenter(
          center: Offset.zero,
          width: side * 0.88,
          height: side * 0.88,
        );
        final stroke = side * 0.125;
        canvas.drawRect(
          rect,
          glowPaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke * 1.25,
        );
        canvas.drawRect(
          rect,
          crispPaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke,
        );
        break;
      case _PsShape.cross:
        final thickness = side * 0.22;
        final barH = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: side, height: thickness),
          Radius.circular(thickness / 2),
        );
        final barV = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: thickness, height: side),
          Radius.circular(thickness / 2),
        );
        canvas.drawRRect(barH, glowPaint..style = PaintingStyle.fill);
        canvas.drawRRect(barV, glowPaint..style = PaintingStyle.fill);
        canvas.drawRRect(barH, crispPaint..style = PaintingStyle.fill);
        canvas.drawRRect(barV, crispPaint..style = PaintingStyle.fill);
        break;
      case _PsShape.triangle:
        // Centered on the equilateral centroid (y = 0.644 * side).
        final cy = side * 0.644;
        final path = Path()
          ..fillType = PathFillType.evenOdd
          ..moveTo(0, side * 0.067 - cy)
          ..lineTo(side * 0.5, side * 0.933 - cy)
          ..lineTo(-side * 0.5, side * 0.933 - cy)
          ..close()
          ..moveTo(0, side * 0.318 - cy)
          ..lineTo(-side * 0.282, side * 0.807 - cy)
          ..lineTo(side * 0.282, side * 0.807 - cy)
          ..close();
        canvas.drawPath(path, glowPaint..style = PaintingStyle.fill);
        canvas.drawPath(path, crispPaint..style = PaintingStyle.fill);
        break;
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(_spritePx.toInt(), _spritePx.toInt());
    picture.dispose();
    return image;
  }
}

class WrappedPsSymbols extends StatefulWidget {
  final WrappedPalette palette;
  final WrappedPsSymbolsVariant variant;
  final double opacity;
  final Color? accentTint;

  const WrappedPsSymbols({
    super.key,
    required this.palette,
    this.variant = WrappedPsSymbolsVariant.full,
    this.opacity = 1.0,
    this.accentTint,
  });

  @override
  State<WrappedPsSymbols> createState() => _WrappedPsSymbolsState();
}

class _WrappedPsSymbolsState extends State<WrappedPsSymbols>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  DateTime _start = DateTime.now();
  _SpriteAtlas? _atlas = _SpriteAtlas.cached;

  @override
  void initState() {
    super.initState();
    _start = DateTime.now();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
    if (_atlas == null) {
      _SpriteAtlas.ensure().then((atlas) {
        if (mounted) setState(() => _atlas = atlas);
      });
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final isClassic = widget.palette.mode == WrappedColorMode.classic;
    final colors = isClassic
        ? const [
            Color(0xFFA8CEFF), // triangle
            Color(0xFF209AFF), // circle
            Color(0xFF4AA6FF), // square
            Color(0xFF1C92FF), // cross
          ]
        : [
            Color.lerp(widget.palette.heroAccentA, Colors.white, 0.28)!,
            widget.palette.heroAccentA,
            widget.palette.heroAccentC,
            widget.palette.heroAccentB,
          ];

    final isBokeh = widget.variant == WrappedPsSymbolsVariant.bokeh;
    final atlas = _atlas;
    final paint = disabled
        ? CustomPaint(
            painter: _PsSymbolsPainter(
              elapsedSeconds: 0,
              colors: colors,
              opacity: widget.opacity,
              reducedMotion: true,
              bokeh: isBokeh,
              accentTint: widget.accentTint,
              sprites: atlas == null ? null : (isBokeh ? atlas.bokeh : atlas.full),
            ),
          )
        : AnimatedBuilder(
            animation: _clock,
            builder: (_, __) {
              final elapsed =
                  DateTime.now().difference(_start).inMilliseconds / 1000.0;
              return CustomPaint(
                painter: _PsSymbolsPainter(
                  elapsedSeconds: elapsed,
                  colors: colors,
                  opacity: widget.opacity,
                  reducedMotion: false,
                  bokeh: isBokeh,
                  accentTint: widget.accentTint,
                  sprites: atlas == null ? null : (isBokeh ? atlas.bokeh : atlas.full),
                ),
              );
            },
          );

    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox.expand(child: paint),
      ),
    );
  }
}

class _PsSymbolsPainter extends CustomPainter {
  final double elapsedSeconds;
  final List<Color> colors;
  final double opacity;
  final bool reducedMotion;
  final bool bokeh;
  final Color? accentTint;
  final Map<_PsShape, ui.Image>? sprites;

  const _PsSymbolsPainter({
    required this.elapsedSeconds,
    required this.colors,
    required this.opacity,
    required this.reducedMotion,
    required this.bokeh,
    required this.sprites,
    this.accentTint,
  });

  static final Paint _imgPaint = Paint()..filterQuality = FilterQuality.low;

  @override
  void paint(Canvas canvas, Size size) {
    final vmin = math.min(size.width, size.height) / 100.0;
    final vw = size.width / 100.0;
    final vh = size.height / 100.0;

    // Soft ambient glows without recreating heavy blur passes.
    final ambientT = reducedMotion ? 0.0 : math.sin(elapsedSeconds / 24.0 * math.pi);
    final glowA = bokeh ? (accentTint ?? colors[1]) : colors[1];
    final glowB = colors[2];
    final glowAlphaA = bokeh ? 0.20 * opacity : 0.14 * opacity;
    final glowAlphaB = bokeh ? 0.14 * opacity : 0.11 * opacity;
    final cA = bokeh
        ? Offset(size.width * (0.24 + ambientT * 0.04), size.height * (0.28 - ambientT * 0.02))
        : Offset(size.width * (0.38 + ambientT * 0.04), size.height * (0.34 - ambientT * 0.02));
    final cB = bokeh
        ? Offset(size.width * (0.78 - ambientT * 0.03), size.height * (0.72 + ambientT * 0.03))
        : Offset(size.width * (0.68 - ambientT * 0.03), size.height * (0.62 + ambientT * 0.03));
    canvas.drawCircle(
      cA,
      vmin * 50,
      Paint()
        ..shader = RadialGradient(
          colors: [
            glowA.withValues(alpha: glowAlphaA),
            glowA.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: cA, radius: vmin * 50)),
    );
    canvas.drawCircle(
      cB,
      vmin * 44,
      Paint()
        ..shader = RadialGradient(
          colors: [
            glowB.withValues(alpha: glowAlphaB),
            glowB.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: cB, radius: vmin * 44)),
    );

    final atlas = sprites;
    if (atlas == null) return;

    const list = _psSymbols;
    const ratio = _spritePx / _spriteSymbolSide;
    for (var i = 0; i < list.length; i++) {
      final s = list[i];
      final dur = bokeh ? s.durS * 1.25 : s.durS;
      final peak = bokeh ? math.min(0.42, s.peak * 0.56) : s.peak;
      final raw = reducedMotion
          ? 0.5
          : ((elapsedSeconds - s.delayS) % dur) / dur;
      final t = raw < 0 ? raw + 1 : raw;

      final double fade;
      if (reducedMotion) {
        fade = peak;
      } else if (t < 0.05) {
        fade = 0;
      } else if (t < 0.22) {
        fade = peak * ((t - 0.05) / 0.17);
      } else if (t < 0.74) {
        fade = peak;
      } else if (t < 0.92) {
        fade = peak * (1 - (t - 0.74) / 0.18);
      } else {
        fade = 0;
      }
      final alpha = (fade * opacity).clamp(0.0, 1.0);
      if (alpha <= 0.004) continue;

      final img = atlas[s.shape];
      if (img == null) continue;

      final px = s.xPct * vw + (reducedMotion ? 0 : s.dxVw * vw * t);
      final py = s.yPct * vh + (reducedMotion ? 0 : s.dyVh * vh * t);
      final side = (bokeh ? s.sizeVmin * 1.75 : s.sizeVmin) * vmin;
      final scale = reducedMotion ? 1.0 : (s.s0 + (s.s1 - s.s0) * t);
      final angle =
          (reducedMotion ? s.r0Deg : (s.r0Deg + (s.r1Deg - s.r0Deg) * t)) *
              (math.pi / 180.0);

      final color = (bokeh && accentTint != null && i % 3 == 1)
          ? accentTint!
          : switch (s.shape) {
              _PsShape.triangle => colors[0],
              _PsShape.circle => colors[1],
              _PsShape.square => colors[2],
              _PsShape.cross => colors[3],
            };

      final boxSide = side * ratio;
      final half = boxSide / 2;

      _imgPaint.colorFilter = ColorFilter.mode(
        color.withValues(alpha: alpha),
        BlendMode.modulate,
      );

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(angle);
      canvas.scale(scale);
      canvas.drawImageRect(
        img,
        _spriteSrc,
        Rect.fromLTRB(-half, -half, half, half),
        _imgPaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PsSymbolsPainter oldDelegate) =>
      oldDelegate.elapsedSeconds != elapsedSeconds ||
      oldDelegate.sprites != sprites ||
      oldDelegate.opacity != opacity ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.bokeh != bokeh ||
      oldDelegate.accentTint != accentTint ||
      oldDelegate.colors[0] != colors[0] ||
      oldDelegate.colors[1] != colors[1] ||
      oldDelegate.colors[2] != colors[2] ||
      oldDelegate.colors[3] != colors[3];
}
