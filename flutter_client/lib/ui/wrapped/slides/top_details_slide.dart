import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_carousel.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class TopDetailsSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final ValueChanged<WrappedTopGame> onSelectGame;
  final Color? accentColor;
  final String resetToken;

  const TopDetailsSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.onSelectGame,
    this.accentColor,
    this.resetToken = '',
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final desktop = size.width >= 900;
    final accent = accentColor ?? palette.accentA;
    final trackW = math.max(320.0, size.width - (desktop ? 120.0 : 32.0));
    final fraction =
        desktop ? (290.0 / trackW).clamp(0.28, 0.38) : 0.74;
    final height = desktop ? 480.0 : math.max(460.0, size.height * 0.62);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR TOP GAMES IN DETAIL',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: WrappedCarousel(
            label: 'Top games carousel',
            itemCount: data.topGames.length,
            itemFraction: fraction,
            height: height,
            progressColor: accent,
            palette: palette,
            itemBuilder: (ctx, idx, px) {
              final g = data.topGames[idx];
              final pct = g.pctOfTotal > 0
                  ? g.pctOfTotal
                  : computeSharePct(g.hours, data.totals.hours);
              return Semantics(
                button: true,
                label: g.sessions != null
                    ? 'Inspect ${g.title}, ${g.hours} hours, ${g.sessions} sessions'
                    : 'Inspect ${g.title}, ${g.hours} hours played',
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => onSelectGame(g),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: idx == 0 ? accent : palette.border,
                        width: idx == 0 ? 1.8 : 1.0,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        WrappedPoster(
                          title: g.title,
                          coverUrl: g.coverUrl,
                          parallaxX: px,
                          showTitle: false,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.24, 0.48, 0.72, 1.0],
                              colors: [
                                Colors.black.withValues(alpha: 0.42),
                                Colors.transparent,
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.72),
                                Colors.black.withValues(alpha: 0.95),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '#${g.rank}',
                                      style: TextStyle(
                                        color: palette.onAccentA,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white24,
                                      ),
                                    ),
                                    child: const Text(
                                      'Tap for details',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      4,
                                      4,
                                      12,
                                      4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.58),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        WrappedPieRing(
                                          percent: pct,
                                          active: active,
                                          resetToken: resetToken,
                                          color: accent,
                                          trackColor: Colors.white24,
                                          textColor: Colors.white,
                                          size: 42,
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'of your total\nplaytime',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            height: 1.15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    g.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: desktop ? 17 : 15,
                                      fontWeight: FontWeight.w900,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _statPill('${g.hours}h'),
                                      if (g.sessions != null) ...[
                                        const SizedBox(width: 8),
                                        _statPill('${g.sessions} sessions'),
                                      ],
                                    ],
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
          'Select any game to inspect playtime and trophy details.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: desktop ? 14 : 12.5,
          ),
        ),
      ],
    );
  }

  Widget _statPill(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      );
}
