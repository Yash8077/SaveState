import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';
import '../wrapped_tokens.dart';

class YearGridSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final ValueChanged<int> onSelectMonth;
  final Color? accentColor;
  final String resetToken;

  const YearGridSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.onSelectMonth,
    this.accentColor,
    this.resetToken = '',
  });

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final accent = accentColor ?? palette.accentB;
    final maxHours = data.months.fold<int>(
      1,
      (best, m) => m.hours > best ? m.hours : best,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: desktop ? 980 : 540),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WrappedTypeHeading(
            text: 'HOW ${data.year} PLAYED OUT',
            active: active,
            resetToken: resetToken,
            palette: palette,
            accentColor: accent,
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.months.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: desktop
                  ? (data.months.length <= 6 ? 3 : 4)
                  : (data.months.length <= 6 ? 2 : 3),
              crossAxisSpacing: desktop ? 14 : 8,
              mainAxisSpacing: desktop ? 14 : 8,
              childAspectRatio: desktop ? 1.42 : 1.12,
              mainAxisExtent: desktop ? 132 : null,
            ),
            itemBuilder: (_, idx) {
              final m = data.months[idx];
              final pct = (m.hours / maxHours).clamp(0.12, 1.0);
              return WrappedReveal(
                active: active,
                resetToken: resetToken,
                index: idx % 5,
                fadeOnly: true,
                child: Material(
                  color: palette.panelHigh,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelectMonth(idx),
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: desktop ? 110 : WrappedMotionTokens.minTapTarget,
                        minHeight: desktop ? 110 : WrappedMotionTokens.minTapTarget,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: m.hours == maxHours ? accent : palette.border,
                          width: m.hours == maxHours ? 1.8 : 1,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Opacity(
                            opacity: 0.25 + pct * 0.45,
                            child: WrappedPoster(
                              title: m.topGame.title,
                              coverUrl: m.topGame.coverUrl,
                              compact: true,
                              showTitle: false,
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.35),
                                  Colors.black.withValues(alpha: 0.86),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  monthShortName(m.month),
                                  style: TextStyle(
                                    color: m.hours == maxHours
                                        ? accent
                                        : Colors.white,
                                    fontSize: desktop ? 13 : 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                Text(
                                  '${m.hours}h',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: desktop ? 19 : 15,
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
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 7,
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _chip('${data.rhythm.daysPlayed} active days', accent),
                _chip(streakLabel(data.rhythm.longestStreak), palette.textMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: palette.panelHigh,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      );
}
