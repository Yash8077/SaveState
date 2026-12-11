import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_carousel.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';
import '../wrapped_tokens.dart';

class TopDetailsSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final ValueChanged<WrappedTopGame> onSelectGame;

  const TopDetailsSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.onSelectGame,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR TOP GAMES IN DETAIL',
          active: active,
          palette: palette,
        ),
        const SizedBox(height: 22),
        WrappedReveal(
          active: active,
          index: 1,
          child: WrappedCarousel(
            label: 'Top games in detail',
            itemCount: data.topGames.length,
            itemFraction: 0.72,
            height: 274,
            progressColor: palette.accentA,
            palette: palette,
            itemBuilder: (context, idx, parallaxX) {
              final g = data.topGames[idx];
              final pct = g.pctOfTotal > 0
                  ? g.pctOfTotal
                  : computeSharePct(g.hours, data.totals.hours);
              return Material(
                color: palette.heroBg,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelectGame(g),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: palette.accentA, width: 1.6),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        WrappedPoster(
                          title: g.title,
                          coverUrl: g.coverUrl,
                          parallaxX: parallaxX,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.45),
                                Colors.black.withValues(alpha: 0.56),
                                Colors.black.withValues(alpha: 0.92),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${g.rank}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Container(
                                    width: WrappedMotionTokens.minTapTarget,
                                    height: WrappedMotionTokens.minTapTarget,
                                    decoration: BoxDecoration(
                                      color: palette.accentA,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.add_rounded,
                                      size: 22,
                                      color: palette.onAccentA,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  WrappedPieRing(
                                    percent: pct,
                                    active: active,
                                    color: palette.heroAccentA,
                                    trackColor: palette.heroBorder,
                                    textColor: Colors.white,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$pct% of your total playtime',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      g.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${g.hours}h',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Select a game to inspect hours, sessions, and milestones.',
          textAlign: TextAlign.center,
          style: TextStyle(color: palette.textMuted, fontSize: 12.5),
        ),
      ],
    );
  }
}
