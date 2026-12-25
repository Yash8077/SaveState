import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';

class RhythmSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final Color? accentColor;
  final String resetToken;

  const RhythmSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    this.accentColor,
    this.resetToken = '',
  });

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final accent = accentColor ?? palette.accentC;
    final rhythm = data.rhythm;
    final peakDay = busiestWeekday(rhythm.weekdayHours);
    final peakMonth = busiestMonth(data.months);
    final maxWeekday = rhythm.weekdayHours.fold<int>(
      1,
      (best, h) => h > best ? h : best,
    );

    final chartCard = WrappedReveal(
      active: active,
      resetToken: resetToken,
      index: 1,
      child: Container(
        padding: EdgeInsets.all(desktop ? 22 : 16),
        decoration: BoxDecoration(
          color: palette.panelHigh,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'WEEKDAY RHYTHM',
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Peak: ${peakDay.fullLabel} (${peakDay.pct}%)',
                  style: TextStyle(
                    color: accent,
                    fontSize: desktop ? 14 : 12,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: desktop ? 190 : 148,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${rhythm.weekdayHours[i]}h',
                            style: TextStyle(
                              color: i == peakDay.index
                                  ? accent
                                  : palette.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          WrappedSpringBar(
                            fraction: (rhythm.weekdayHours[i] / maxWeekday)
                                .clamp(0.08, 1.0),
                            active: active,
                            resetToken: resetToken,
                            vertical: true,
                            thickness: desktop ? 24 : 16,
                            length: desktop ? 124 : 90,
                            color: i == peakDay.index ? accent : palette.accentA,
                            trackColor: palette.panel,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            weekdayShortLabels[i],
                            style: TextStyle(
                              color: i == peakDay.index
                                  ? palette.text
                                  : palette.textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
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
    );

    final statsGrid = Column(
      children: [
        _statTile(
          index: 2,
          title: 'BIGGEST DAY',
          headline:
              '${rhythm.biggestDay.hours}h on ${formatWrappedDay(rhythm.biggestDay.date)}',
          sub: rhythm.biggestDay.game,
          color: accent,
          desktop: desktop,
        ),
        const SizedBox(height: 12),
        _statTile(
          index: 3,
          title: 'MOST-RETURNED-TO GAME',
          headline: rhythm.mostReturnedGame.title,
          sub: '${rhythm.mostReturnedGame.daysPlayed} days played',
          color: palette.accentB,
          desktop: desktop,
        ),
        if (peakMonth != null) ...[
          const SizedBox(height: 12),
          _statTile(
            index: 4,
            title: 'BUSIEST MONTH',
            headline: '${peakMonth.name} · ${peakMonth.hours}h',
            sub: 'Led by ${peakMonth.topGameTitle}',
            color: palette.accentA,
            desktop: desktop,
          ),
        ],
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR RHYTHM',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
        ),
        const SizedBox(height: 22),
        if (desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 6, child: chartCard),
              const SizedBox(width: 28),
              Expanded(flex: 5, child: statsGrid),
            ],
          )
        else ...[
          chartCard,
          const SizedBox(height: 14),
          statsGrid,
        ],
      ],
    );
  }

  Widget _statTile({
    required int index,
    required String title,
    required String headline,
    required String sub,
    required Color color,
    required bool desktop,
  }) {
    return WrappedReveal(
      active: active,
      resetToken: resetToken,
      index: index,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(desktop ? 16 : 14),
        decoration: BoxDecoration(
          color: palette.panelHigh,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              headline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.text,
                fontSize: desktop ? 18 : 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.textMuted,
                fontSize: desktop ? 14 : 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
