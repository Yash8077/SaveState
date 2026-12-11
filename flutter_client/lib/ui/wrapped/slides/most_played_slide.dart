import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class MostPlayedSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;

  const MostPlayedSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
  });

  @override
  Widget build(BuildContext context) {
    final lead = data.topGames.isNotEmpty ? data.topGames.first : null;
    final rest = data.topGames.skip(1).take(4).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 620;
        final heroCard = lead == null
            ? const SizedBox.shrink()
            : WrappedReveal(
                active: active,
                index: 1,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.panelHigh,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 10,
                        child: WrappedPoster(
                          title: lead.title,
                          coverUrl: lead.coverUrl,
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: palette.accentA,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${lead.rank}',
                              style: TextStyle(
                                color: palette.onAccentA,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lead.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Row(
                                  children: [
                                    CountUpText(
                                      value: lead.hours,
                                      active: active,
                                      resetToken: resetToken,
                                      suffix: ' hours',
                                      style: TextStyle(
                                        color: palette.accentA,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      ' · ${lead.pctOfTotal > 0 ? lead.pctOfTotal : computeSharePct(lead.hours, data.totals.hours)}% of year',
                                      style: TextStyle(
                                        color: palette.textMuted,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );

        final listColumn = Column(
          children: [
            for (var i = 0; i < rest.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WrappedReveal(
                  active: active,
                  index: i + 2,
                  child: _rankRow(rest[i]),
                ),
              ),
          ],
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WrappedTypeHeading(
              text: 'YOUR MOST-PLAYED GAMES',
              active: active,
              palette: palette,
            ),
            const SizedBox(height: 22),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 11, child: heroCard),
                  const SizedBox(width: 24),
                  Expanded(flex: 10, child: listColumn),
                ],
              )
            else ...[
              heroCard,
              const SizedBox(height: 16),
              listColumn,
            ],
          ],
        );
      },
    );
  }

  Widget _rankRow(WrappedTopGame g) {
    final pct =
        g.pctOfTotal > 0 ? g.pctOfTotal : computeSharePct(g.hours, data.totals.hours);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${g.rank}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.accentA,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 48,
            height: 48,
            child: WrappedPoster(
              title: g.title,
              coverUrl: g.coverUrl,
              compact: true,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        g.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${g.hours}h',
                      style: TextStyle(
                        color: palette.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                WrappedSpringBar(
                  fraction: (pct / 30).clamp(0.08, 1.0),
                  active: active,
                  color: palette.accentA,
                  trackColor: palette.panelHigh,
                  thickness: 7,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
