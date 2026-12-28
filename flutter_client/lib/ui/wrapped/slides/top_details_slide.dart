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
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final desktop = size.width >= 900;
    final availH =
        (size.height - mq.padding.top - mq.padding.bottom - 84.0)
            .clamp(380.0, 960.0);
    final accent = accentColor ?? palette.accentA;
    final trackW = math.max(320.0, size.width - (desktop ? 140.0 : 32.0));
    final desktopHeight = (availH - 188.0).clamp(320.0, 460.0);
    final fraction = desktop
        ? ((desktopHeight * 0.68) / trackW).clamp(0.24, 0.36)
        : 0.82;
    final mobileCardW = math.max(240.0, size.width * fraction - 12.0);
    final height = desktop
        ? desktopHeight
        : (mobileCardW * 1.38).clamp(380.0, size.height * 0.54);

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
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: idx == 0 ? 0.24 : 0.14),
                        width: 1.2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                        WrappedPoster(
                          title: g.title,
                          coverUrl: g.coverUrl,
                          parallaxX: px,
                          enableParallax: true,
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
                                mainAxisAlignment: MainAxisAlignment.start,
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
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _statPill('${g.hours}h'),
                                      if (g.sessions != null)
                                        _statPill('${g.sessions} sessions'),
                                      _shareChip(pct, accent),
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

  Widget _shareChip(int pct, Color accent) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                value: (pct / 100).clamp(0.04, 1.0),
                strokeWidth: 2.2,
                color: accent,
                backgroundColor: Colors.white24,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '$pct% total',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );

  Widget _statPill(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      );
}
