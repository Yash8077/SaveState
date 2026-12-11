import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class YearGridSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final ValueChanged<int> onSelectMonth;

  const YearGridSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        final cols = wide ? 4 : 3;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WrappedTypeHeading(
              text: 'HOW IT PLAYED OUT',
              active: active,
              palette: palette,
            ),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: wide ? 480 : 340),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: data.months.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.84,
                ),
                itemBuilder: (context, idx) {
                  final m = data.months[idx];
                  return WrappedReveal(
                    active: active,
                    index: idx < 6 ? idx : 6,
                    child: Material(
                      color: palette.panelHigh,
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onSelectMonth(idx),
                        child: Semantics(
                          button: true,
                          label:
                              'Jump to ${monthShortName(m.month)}, top game ${m.topGame.title}',
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: palette.border),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: SizedBox.expand(
                                    child: WrappedPoster(
                                      title: m.topGame.title,
                                      coverUrl: m.topGame.coverUrl,
                                      compact: true,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  color: palette.accentB,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    monthShortName(m.month),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: palette.onAccentB,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            WrappedReveal(
              active: active,
              index: 7,
              child: Text.rich(
                TextSpan(
                  style: TextStyle(color: palette.textMuted, fontSize: 13.5),
                  children: [
                    const TextSpan(text: 'You showed up on '),
                    TextSpan(
                      text: '${data.rhythm.daysPlayed} days',
                      style: TextStyle(
                        color: palette.accentB,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const TextSpan(text: '. '),
                    TextSpan(
                      text: streakLabel(data.rhythm.longestStreak),
                      style: TextStyle(
                        color: palette.accentB,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        );
      },
    );
  }
}
