import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class HallOfFameSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final Color? accentColor;
  final String resetToken;
  final ValueChanged<int>? onSelectYear;

  const HallOfFameSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    this.accentColor,
    this.resetToken = '',
    this.onSelectYear,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final desktop = w >= 900;
    final tablet = w >= 660;
    final accent = accentColor ?? palette.accentB;
    final cardW = desktop ? 196.0 : (tablet ? 168.0 : 144.0);
    final posterH = desktop ? 248.0 : (tablet ? 210.0 : 178.0);
    final hoursFmt = NumberFormat.decimalPattern();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'THROUGH THE YEARS',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: desktop ? 20 : 12,
          runSpacing: desktop ? 20 : 12,
          children: [
            for (var i = 0; i < data.hallOfFame.length; i++)
              WrappedReveal(
                active: active,
                resetToken: resetToken,
                index: i,
                child: _yearCard(
                  entry: data.hallOfFame[i],
                  cardW: cardW,
                  posterH: posterH,
                  accent: data.hallOfFame[i].themeId != null
                      ? yearThemeAccent(data.hallOfFame[i].themeId)
                      : accent,
                  isFirst: i == 0,
                  desktop: desktop,
                  hoursFmt: hoursFmt,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        WrappedReveal(
          active: active,
          resetToken: resetToken,
          index: data.hallOfFame.length + 1,
          child: Text(
            'Tap any year to reopen it in its signature theme.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.textMuted,
              fontSize: desktop ? 15 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _yearCard({
    required WrappedHallEntry entry,
    required double cardW,
    required double posterH,
    required Color accent,
    required bool isFirst,
    required bool desktop,
    required NumberFormat hoursFmt,
  }) {
    return Material(
      color: palette.panelHigh,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onSelectYear == null ? null : () => onSelectYear!(entry.year),
        child: Container(
          width: cardW,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isFirst ? accent : palette.border,
              width: isFirst ? 2 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              SizedBox(
                height: posterH,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    WrappedPoster(
                      title: entry.title,
                      coverUrl: entry.coverUrl,
                      showTitle: false,
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${entry.year}',
                          style: const TextStyle(
                            color: Color(0xFF081018),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: desktop ? 13.5 : 12,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    if (entry.hours != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${hoursFmt.format(entry.hours)}h',
                        style: TextStyle(
                          color: accent,
                          fontSize: desktop ? 13 : 12,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
