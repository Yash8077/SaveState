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
    final size = MediaQuery.sizeOf(context);
    final desktop = size.width >= 900;
    final accent = accentColor ?? palette.accentB;
    final showTrophies = data.hasTrophies;
    final trackW = math.max(320.0, size.width - (desktop ? 120.0 : 32.0));
    final fraction =
        desktop ? (312.0 / trackW).clamp(0.28, 0.42) : 0.74;
    final height = desktop ? 500.0 : math.max(440.0, size.height * 0.60);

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
                        border: Border.all(color: palette.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          SizedBox(
                            height: desktop ? 176 : 156,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WrappedPoster(
                                  title: m.topGame.title,
                                  coverUrl: m.topGame.coverUrl,
                                  parallaxX: px,
                                  showTitle: false,
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.9),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 10,
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 44,
                                        height: 56,
                                        child: WrappedPoster(
                                          title: m.topGame.title,
                                          coverUrl: m.topGame.coverUrl,
                                          compact: true,
                                          showTitle: false,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Your top game',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              m.topGame.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: desktop ? 14 : 12.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${m.topGame.hours}h',
                                        style: TextStyle(
                                          color: accent,
                                          fontSize: 13.5,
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
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _row('Total Hours Played', '${m.hours}h',
                                      desktop),
                                  _row('Games Played', '${m.gamesPlayed}',
                                      desktop),
                                  if (showTrophies && m.trophies != null) ...[
                                    _row(
                                      'Trophies Earned',
                                      '${m.trophies!.total}',
                                      desktop,
                                    ),
                                    Divider(color: palette.border, height: 6),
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
                              ),
                            ),
                          ),
                        ],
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
