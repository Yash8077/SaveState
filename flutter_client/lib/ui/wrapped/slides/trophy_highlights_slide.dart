import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../../widgets/trophy_tier.dart';
import '../wrapped_carousel.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class TrophyHighlightsSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final Color? accentColor;
  final String resetToken;

  const TrophyHighlightsSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    this.accentColor,
    this.resetToken = '',
  });

  @override
  Widget build(BuildContext context) {
    final t = data.trophies;
    if (t == null || !t.hasHighlights) {
      return const SizedBox.shrink();
    }
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final desktop = size.width >= 900;
    final availH =
        (size.height - mq.padding.top - mq.padding.bottom - 84.0)
            .clamp(380.0, 960.0);
    final accent = accentColor ?? palette.accentC;
    final trackW = math.max(320.0, size.width - (desktop ? 168.0 : 32.0));
    final desktopHeight = (availH - 190.0).clamp(320.0, 430.0);
    final fraction = desktop
        ? ((desktopHeight * 0.68) / trackW).clamp(0.25, 0.36)
        : 0.82;
    final mobileCardW = math.max(240.0, size.width * fraction - 12.0);
    final height = desktop
        ? desktopHeight
        : (mobileCardW * 1.32).clamp(370.0, size.height * 0.53);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'TROPHIES WORTH REMEMBERING',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: WrappedCarousel(
            label: 'Trophy highlights carousel',
            itemCount: t.highlights.length,
            itemFraction: fraction,
            height: height,
            progressColor: accent,
            palette: palette,
            itemBuilder: (ctx, idx, px) {
              final h = t.highlights[idx];
              return Container(
                decoration: BoxDecoration(
                  color: palette.panelHigh,
                  borderRadius: BorderRadius.circular(22),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: palette.border,
                    width: 1.2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Column(
                    children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          WrappedPoster(
                            title: h.game,
                            coverUrl: h.coverUrl,
                            parallaxX: px,
                            enableParallax: true,
                            showTitle: false,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.85),
                                ],
                              ),
                            ),
                          ),
                          if (h.date != null)
                            Positioned(
                              left: 12,
                              top: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.68),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  formatWrappedDay(h.date!),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            right: 12,
                            bottom: 10,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.85),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white30),
                              ),
                              child: TrophyTierIcon(
                                type: h.tier,
                                size: 34,
                                graded: false,
                                shrinkWrapWidth: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      color: palette.panel,
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.text,
                              fontSize: desktop ? 15 : 13.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            h.game,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: accent,
                              fontSize: desktop ? 13 : 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            h.desc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.textMuted,
                              fontSize: desktop ? 12.5 : 11.5,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            style: TextStyle(
              color: palette.textMuted,
              fontSize: desktop ? 15 : 12.5,
            ),
            children: [
              TextSpan(
                text: '${t.highlights.length}',
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const TextSpan(text: ' trophies worth remembering · Biggest haul: '),
              TextSpan(
                text: t.biggestHaulGame,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
