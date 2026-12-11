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
  final void Function(void Function(int idx) jump) onCarouselReady;

  const MonthlyBreakdownSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.onCarouselReady,
  });

  @override
  Widget build(BuildContext context) {
    final showTrophies = data.hasTrophies;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR MONTHLY BREAKDOWN',
          active: active,
          palette: palette,
        ),
        const SizedBox(height: 20),
        WrappedReveal(
          active: active,
          index: 1,
          child: WrappedCarousel(
            label: 'Monthly breakdown',
            itemCount: data.months.length,
            itemFraction: 0.78,
            height: showTrophies ? 356 : 292,
            progressColor: palette.accentB,
            palette: palette,
            onReady: onCarouselReady,
            itemBuilder: (context, idx, parallaxX) {
              final m = data.months[idx];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    monthFullName(m.month).toUpperCase(),
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.panelHigh,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.accentB, width: 1.6),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          SizedBox(
                            height: 152,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WrappedPoster(
                                  title: m.topGame.title,
                                  coverUrl: m.topGame.coverUrl,
                                  parallaxX: parallaxX,
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.88),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 10,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'YOUR TOP GAME',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.8,
                                              ),
                                            ),
                                            Text(
                                              m.topGame.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${m.topGame.hours}h',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: [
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
                                  const EdgeInsets.fromLTRB(14, 10, 14, 12),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _row('Total Hours Played', '${m.hours}'),
                                  _row('Games Played', '${m.gamesPlayed}'),
                                  if (showTrophies && m.trophies != null) ...[
                                    _row(
                                      'Trophies Earned',
                                      '${m.trophies!.total}',
                                    ),
                                    Divider(color: palette.border, height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        _miniTier(
                                            'platinum', m.trophies!.platinum),
                                        _miniTier('gold', m.trophies!.gold),
                                        _miniTier('silver', m.trophies!.silver),
                                        _miniTier('bronze', m.trophies!.bronze),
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
          style: TextStyle(color: palette.textMuted, fontSize: 12.5),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: palette.textMuted, fontSize: 12)),
        Text(
          value,
          style: TextStyle(
            color: palette.text,
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _miniTier(String tier, int count) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrophyTierIcon(type: tier, size: 19),
        const SizedBox(height: 2),
        Text(
          '$count',
          style: TextStyle(
            color: palette.text,
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
