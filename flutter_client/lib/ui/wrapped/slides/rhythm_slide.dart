import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';

class RhythmSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;

  const RhythmSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final maxHours = data.rhythm.weekdayHours.fold<int>(1, math.max);
    final peakDay = busiestWeekday(data.rhythm.weekdayHours);
    final peakMonth = busiestMonth(data.months);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WrappedTypeHeading(
            text: 'YOUR RHYTHM',
            active: active,
            palette: palette,
          ),
          const SizedBox(height: 20),
          WrappedReveal(
            active: active,
            index: 1,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              decoration: BoxDecoration(
                color: palette.panelHigh,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${data.rhythm.weekdayHours[i]}h',
                              style: TextStyle(
                                color: i == peakDay.index
                                    ? palette.accentA
                                    : palette.textMuted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            WrappedSpringBar(
                              fraction:
                                  (data.rhythm.weekdayHours[i] / maxHours)
                                      .clamp(0.06, 1.0),
                              active: active,
                              color: i == peakDay.index
                                  ? palette.accentA
                                  : palette.accentB,
                              trackColor: palette.panel,
                              vertical: true,
                              thickness: 24,
                              length: 96,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              weekdayShortLabels[i],
                              style: TextStyle(
                                color: i == peakDay.index
                                    ? palette.accentA
                                    : palette.text,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 520;
              final cards = [
                _statCard(
                  icon: Icons.local_fire_department_rounded,
                  color: palette.accentA,
                  label: 'Busiest Weekday',
                  value:
                      '${peakDay.fullLabel} (${peakDay.hours}h · ${peakDay.pct}%)',
                ),
                _statCard(
                  icon: Icons.emoji_events_outlined,
                  color: palette.accentB,
                  label: 'Biggest Single Day',
                  value:
                      '${formatWrappedDay(data.rhythm.biggestDay.date)} · ${data.rhythm.biggestDay.hours}h in ${data.rhythm.biggestDay.game}',
                ),
                _statCard(
                  icon: Icons.sports_esports_outlined,
                  color: palette.accentC,
                  label: 'Most Returned Game',
                  value:
                      '${data.rhythm.mostReturnedGame.title} (${data.rhythm.mostReturnedGame.daysPlayed} days)',
                ),
                if (peakMonth != null)
                  _statCard(
                    icon: Icons.calendar_today_outlined,
                    color: palette.accentA,
                    label: 'Busiest Month',
                    value:
                        '${peakMonth.name} (${peakMonth.hours}h · Top: ${peakMonth.topGameTitle})',
                  ),
              ];

              if (!twoCols) {
                return Column(
                  children: [
                    for (var i = 0; i < cards.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: WrappedReveal(
                          active: active,
                          index: i + 2,
                          child: cards[i],
                        ),
                      ),
                  ],
                );
              }

              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.9,
                children: [
                  for (var i = 0; i < cards.length; i++)
                    WrappedReveal(active: active, index: i + 2, child: cards[i]),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
