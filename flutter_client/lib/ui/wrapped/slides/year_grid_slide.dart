import 'dart:math' as math;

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
    final mq = MediaQuery.of(context);
    final desktop = mq.size.width >= 900;
    final availH =
        (mq.size.height - mq.padding.top - mq.padding.bottom - 84.0)
            .clamp(380.0, 960.0);
    final accent = accentColor ?? palette.accentB;
    final maxHours = data.months.fold<int>(
      1,
      (best, m) => m.hours > best ? m.hours : best,
    );

    final cols = desktop
        ? (data.months.length <= 6 ? 3 : 4)
        : (data.months.length <= 6 ? 2 : 3);
    final rows = math.max(1, (data.months.length / cols).ceil());
    final gap = desktop ? 14.0 : 8.0;
    final desktopMaxTileH =
        ((availH - 150.0 - gap * (rows - 1)) / rows).clamp(132.0, 232.0);
    return ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktop ? 960 : 540),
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
                LayoutBuilder(
                  builder: (_, box) {
                    final tileW = (box.maxWidth - gap * (cols - 1)) / cols;
                    final tileH = desktop
                        ? (tileW * 0.72).clamp(132.0, desktopMaxTileH)
                        : tileW / 1.12;
                    return Wrap(
                      alignment: WrapAlignment.center,
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (var idx = 0; idx < data.months.length; idx++)
                          Builder(
                            builder: (_) {
                              final m = data.months[idx];
                              final pct = (m.hours / maxHours).clamp(0.12, 1.0);
                              final isPeak = m.hours == maxHours;
                              return SizedBox(
                                width: tileW,
                                height: tileH,
                                child: WrappedReveal(
                                  active: active,
                                  resetToken: resetToken,
                                  index: idx % 5,
                                  fadeOnly: true,
                                  child: Material(
                                    color: palette.panelHigh,
                                    borderRadius: BorderRadius.circular(16),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () => onSelectMonth(idx),
                                      child: Container(
                                        constraints: BoxConstraints(
                                          minWidth: desktop
                                              ? 110
                                              : WrappedMotionTokens.minTapTarget,
                                          minHeight: desktop
                                              ? 110
                                              : WrappedMotionTokens.minTapTarget,
                                        ),
                                        foregroundDecoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: isPeak
                                                ? accent.withValues(alpha: 0.85)
                                                : Colors.white.withValues(alpha: 0.16),
                                            width: isPeak ? 1.5 : 1,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(16),
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                            WrappedPoster(
                                              title: m.topGame.title,
                                              coverUrl: m.topGame.coverUrl,
                                              compact: true,
                                              showTitle: false,
                                            ),
                                            DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  stops: const [0.0, 0.34, 0.62, 1.0],
                                                  colors: [
                                                    Colors.black.withValues(alpha: 0.46),
                                                    Colors.transparent,
                                                    Colors.black.withValues(alpha: 0.12),
                                                    Colors.black.withValues(alpha: 0.82),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.all(desktop ? 12 : 10),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        monthShortName(m.month),
                                                        style: TextStyle(
                                                          color: isPeak
                                                              ? accent
                                                              : Colors.white,
                                                          fontSize: desktop ? 13 : 11,
                                                          fontWeight: FontWeight.w900,
                                                          letterSpacing: 1.0,
                                                          shadows: const [
                                                            Shadow(
                                                              color: Colors.black54,
                                                              blurRadius: 6,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      if (isPeak)
                                                        Text(
                                                          'PEAK',
                                                          style: TextStyle(
                                                            color: accent,
                                                            fontSize: 9.5,
                                                            fontWeight: FontWeight.w900,
                                                            letterSpacing: 0.8,
                                                            shadows: const [
                                                              Shadow(
                                                                color: Colors.black54,
                                                                blurRadius: 6,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        '${m.hours}h',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: desktop ? 19 : 16,
                                                          fontWeight: FontWeight.w900,
                                                          fontFeatures: const [
                                                            FontFeature.tabularFigures(),
                                                          ],
                                                        ),
                                                      ),
                                                      const SizedBox(height: 5),
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(999),
                                                        child: Container(
                                                          height: 4,
                                                          width: double.infinity,
                                                          color: Colors.white24,
                                                          alignment:
                                                              Alignment.centerLeft,
                                                          child: FractionallySizedBox(
                                                            widthFactor: pct,
                                                            child: ColoredBox(
                                                              color: isPeak
                                                                  ? accent
                                                                  : Colors.white,
                                                              child:
                                                                  const SizedBox.expand(),
                                                            ),
                                                          ),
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
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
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
