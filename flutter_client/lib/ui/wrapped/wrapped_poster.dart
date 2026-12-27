import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/types.dart';
import '../../models/wrapped_derived.dart';

class WrappedPoster extends StatelessWidget {
  final String title;
  final String? coverUrl;
  final double parallaxX;
  final bool enableParallax;
  final bool compact;
  final bool showTitle;
  final BorderRadius? borderRadius;
  final Alignment alignment;

  const WrappedPoster({
    super.key,
    required this.title,
    this.coverUrl,
    this.parallaxX = 0,
    this.enableParallax = false,
    this.compact = false,
    this.showTitle = true,
    this.borderRadius,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = _GeneratedPoster(
      title: title,
      compact: compact,
      showTitle: showTitle,
      parallaxX: parallaxX,
    );

    Widget content;
    final raw = coverUrl?.trim();
    if (raw != null && raw.startsWith('/wrapped/')) {
      content = Transform.translate(
        offset: Offset(enableParallax ? parallaxX : 0, 0),
        child: Transform.scale(
          // Constant scale when parallax is active prevents snap-zoom pop at parallaxX == 0.
          scale: enableParallax ? 1.06 : 1.0,
          child: Image.asset(
            'assets$raw',
            fit: BoxFit.cover,
            alignment: alignment,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => fallback,
          ),
        ),
      );
    } else {
      final url = normalizeArtUrl(coverUrl);
      if (url != null && url.isNotEmpty) {
        content = Transform.translate(
          offset: Offset(enableParallax ? parallaxX : 0, 0),
          child: Transform.scale(
            scale: enableParallax ? 1.06 : 1.0,
            child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              alignment: alignment,
              placeholder: (_, __) => fallback,
              errorWidget: (_, __, ___) => fallback,
            ),
          ),
        );
      } else {
        content = fallback;
      }
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return ClipRect(child: content);
  }
}

class _GeneratedPoster extends StatelessWidget {
  final String title;
  final bool compact;
  final bool showTitle;
  final double parallaxX;

  const _GeneratedPoster({
    required this.title,
    required this.compact,
    required this.showTitle,
    required this.parallaxX,
  });

  @override
  Widget build(BuildContext context) {
    final spec = titlePosterSpec(title.isEmpty ? 'SaveState' : title);
    final hueA = spec.hue;
    final hueB = (spec.hue + 38) % 360;
    final c1 = HSLColor.fromAHSL(1, hueA, 0.62, 0.24).toColor();
    final c2 = HSLColor.fromAHSL(1, hueB, 0.56, 0.12).toColor();
    final strokeA = HSLColor.fromAHSL(0.28, hueA, 0.82, 0.76).toColor();
    final strokeB = HSLColor.fromAHSL(0.24, hueB, 0.78, 0.66).toColor();
    final pillBg = HSLColor.fromAHSL(0.22, hueA, 0.75, 0.78).toColor();
    final ink = HSLColor.fromAHSL(1, hueA, 0.30, 0.96).toColor();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c1, c2],
        ),
      ),
      child: Transform.translate(
        offset: Offset(parallaxX * 0.5, 0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _PosterMotifPainter(
                circleMotif: spec.circleMotif,
                strokeA: strokeA,
                strokeB: strokeB,
              ),
            ),
            if (compact && !showTitle)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    spec.monogram,
                    style: TextStyle(
                      color: ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: EdgeInsets.all(compact ? 6 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!compact)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          spec.monogram,
                          style: TextStyle(
                            color: ink,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.4,
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    if (showTitle && title.isNotEmpty)
                      Text(
                        title.toUpperCase(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ink,
                          fontSize: compact ? 9.5 : 13.5,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PosterMotifPainter extends CustomPainter {
  final bool circleMotif;
  final Color strokeA;
  final Color strokeB;

  const _PosterMotifPainter({
    required this.circleMotif,
    required this.strokeA,
    required this.strokeB,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (circleMotif) {
      canvas.drawCircle(
        Offset(size.width * 0.8, size.height * 0.22),
        size.width * 0.38,
        Paint()
          ..color = strokeA
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      );
      canvas.drawCircle(
        Offset(size.width * 0.18, size.height * 0.82),
        size.width * 0.22,
        Paint()..color = strokeB,
      );
    } else {
      final p1 = Paint()
        ..color = strokeA
        ..strokeWidth = 10;
      final p2 = Paint()
        ..color = strokeB
        ..strokeWidth = 4;
      canvas.drawLine(
        Offset(-12, size.height * 0.9),
        Offset(size.width + 12, size.height * 0.14),
        p1,
      );
      canvas.drawLine(
        Offset(-12, size.height * 1.1),
        Offset(size.width + 12, size.height * 0.34),
        p2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PosterMotifPainter oldDelegate) =>
      oldDelegate.circleMotif != circleMotif ||
      oldDelegate.strokeA != strokeA ||
      oldDelegate.strokeB != strokeB;
}
