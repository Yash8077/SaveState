import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../../widgets/trophy_tier.dart';
import '../wrapped_carousel.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class MonthlyBreakdownSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final void Function(void Function(int idx) fn)? onCarouselReady;
  final Color? accentColor;
  final String resetToken;

  const MonthlyBreakdownSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    this.onCarouselReady,
    this.accentColor,
    this.resetToken = '',
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final desktop = size.width >= 900;
    final availH =
        (size.height - mq.padding.top - mq.padding.bottom - 84.0)
            .clamp(380.0, 960.0);
    final accent = accentColor ?? palette.accentB;
    final showTrophies = data.hasTrophies;
    final trackW = math.max(320.0, size.width - (desktop ? 140.0 : 32.0));
    final desktopHeight = (availH - 188.0).clamp(340.0, 470.0);
    final fraction = desktop
        ? ((desktopHeight * 0.66) / trackW).clamp(0.26, 0.40)
        : 0.82;
    final mobileCardW = math.max(240.0, size.width * fraction - 12.0);
    final height = desktop
        ? desktopHeight
        : (mobileCardW * 1.36).clamp(390.0, size.height * 0.55);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR MONTHLY BREAKDOWN',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: WrappedCarousel(
            label: 'Monthly breakdown carousel',
            itemCount: data.months.length,
            itemFraction: fraction,
            height: height,
            progressColor: accent,
            palette: palette,
            onReady: onCarouselReady,
            itemBuilder: (ctx, idx, px) {
              final m = data.months[idx];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    monthShortName(m.month),
                    style: TextStyle(
                      color: accent,
                      fontSize: desktop ? 14 : 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.panelHigh,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: palette.border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Column(
                          children: [
                          // Banner expands to fill any height difference when a month has 0 trophies.
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WrappedPoster(
                                  title: m.topGame.title,
                                  coverUrl: m.topGame.coverUrl,
                                  parallaxX: px,
                                  enableParallax: true,
                                  showTitle: false,
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: const [0.0, 0.35, 1.0],
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.12),
                                        Colors.black.withValues(alpha: 0.92),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 14,
                                  right: 14,
                                  bottom: 12,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text(
                                              'YOUR TOP GAME',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 1.0,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              m.topGame.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: desktop ? 15 : 13.5,
                                                fontWeight: FontWeight.w900,
                                                height: 1.15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${m.topGame.hours}h',
                                        style: TextStyle(
                                          color: accent,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _row('Total Hours Played', '${m.hours}h',
                                    desktop),
                                const SizedBox(height: 10),
                                _row('Games Played', '${m.gamesPlayed}',
                                    desktop),
                                if (showTrophies) ...[
                                  const SizedBox(height: 10),
                                  _row(
                                    'Trophies Earned',
                                    '${m.trophies?.total ?? 0}',
                                    desktop,
                                  ),
                                  if (m.trophies != null) ...[
                                    const SizedBox(height: 10),
                                    Divider(color: palette.border, height: 1),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        _miniTier(
                                          'platinum',
                                          m.trophies!.platinum,
                                          desktop,
                                        ),
                                        _miniTier(
                                          'gold',
                                          m.trophies!.gold,
                                          desktop,
                                        ),
                                        _miniTier(
                                          'silver',
                                          m.trophies!.silver,
                                          desktop,
                                        ),
                                        _miniTier(
                                          'bronze',
                                          m.trophies!.bronze,
                                          desktop,
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Every month had its own momentum.',
          style: TextStyle(
            color: palette.textMuted,
            fontSize: desktop ? 14 : 12.5,
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value, bool desktop) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: desktop ? 15 : 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: palette.text,
            fontSize: desktop ? 15.5 : 13,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _miniTier(String tier, int count, bool desktop) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrophyTierIcon(
          type: tier,
          size: desktop ? 32 : 28,
          graded: false,
          shrinkWrapWidth: true,
        ),
        SizedBox(width: desktop ? 6 : 4),
        Text(
          '$count',
          style: TextStyle(
            color: palette.text,
            fontSize: desktop ? 15.5 : 13.5,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
