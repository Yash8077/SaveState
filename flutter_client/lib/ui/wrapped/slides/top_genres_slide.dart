import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';

class TopGenresSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;
  final Color? accentColor;

  const TopGenresSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    this.resetToken = '',
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final accents = [palette.accentA, palette.accentB, palette.accentC, palette.accentA];
    final icons = [
      Icons.shield_outlined,
      Icons.sports_esports_outlined,
      Icons.auto_awesome_outlined,
      Icons.explore_outlined,
    ];
    final lead = data.genres.isNotEmpty ? data.genres[0].name : 'favorites';
    final second = data.genres.length > 1 ? data.genres[1].name : 'adventures';

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: desktop ? 760 : 520),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WrappedTypeHeading(
            text: 'YOUR TOP GENRES',
            active: active,
            resetToken: resetToken,
            palette: palette,
            accentColor: accentColor ?? palette.accentA,
          ),
          const SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(desktop ? 26 : 18),
            decoration: BoxDecoration(
              color: palette.panelHigh,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < data.genres.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == data.genres.length - 1 ? 0 : 18,
                    ),
                    child: WrappedReveal(
                      active: active,
                      resetToken: resetToken,
                      index: i + 1,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                icons[i % icons.length],
                                size: desktop ? 24 : 20,
                                color: accents[i % accents.length],
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  data.genres[i].name,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: desktop ? 18 : 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                '${data.genres[i].pct}%',
                                style: TextStyle(
                                  color: accents[i % accents.length],
                                  fontSize: desktop ? 19 : 14,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          WrappedSpringBar(
                            fraction: (data.genres[i].pct / 100).clamp(0.05, 1.0),
                            active: active,
                            resetToken: resetToken,
                            color: accents[i % accents.length],
                            trackColor: palette.panel,
                            thickness: desktop ? 18 : 14,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 5,
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  color: palette.textMuted,
                  fontSize: desktop ? 16.5 : 13.5,
                ),
                children: [
                  const TextSpan(text: 'You kept returning to '),
                  TextSpan(
                    text: lead,
                    style: TextStyle(
                      color: palette.accentA,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: second,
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
      ),
    );
  }
}
