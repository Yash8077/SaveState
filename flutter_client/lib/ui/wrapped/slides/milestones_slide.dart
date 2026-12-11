import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../widgets/trophy_tier.dart';
import '../wrapped_carousel.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class MilestonesSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;

  const MilestonesSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final t = data.trophies;
    if (t == null) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'REMEMBER THE MOMENTS',
          active: active,
          palette: palette,
        ),
        const SizedBox(height: 20),
        WrappedReveal(
          active: active,
          index: 1,
          child: WrappedCarousel(
            label: 'Trophy milestones',
            itemCount: t.milestones.length,
            itemFraction: 0.78,
            height: 316,
            progressColor: palette.accentC,
            palette: palette,
            itemBuilder: (context, idx, parallaxX) {
              final m = t.milestones[idx];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${m.num}',
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.panelHigh,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.accentC, width: 1.6),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WrappedPoster(
                                  title: m.game,
                                  coverUrl: null,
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
                                  bottom: 10,
                                  child: Text(
                                    m.date,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 10,
                                  bottom: 8,
                                  child: Image.asset(
                                    trophyTierAsset(m.tier),
                                    width: 42,
                                    height: 42,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: palette.panel,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: palette.border),
                                  ),
                                  alignment: Alignment.center,
                                  child: TrophyTierIcon(
                                    type: m.tier,
                                    size: 20,
                                    graded: false,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: palette.text,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        m.desc,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: palette.textMuted,
                                          fontSize: 11,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            style: TextStyle(color: palette.textMuted, fontSize: 12.5),
            children: [
              const TextSpan(text: 'You hit '),
              TextSpan(
                text: '${t.milestoneCount}',
                style: TextStyle(
                  color: palette.accentC,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const TextSpan(text: ' trophy milestones. Biggest haul: '),
              TextSpan(
                text: t.biggestHaulGame,
                style: TextStyle(
                  color: palette.accentC,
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
