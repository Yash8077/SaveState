import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';

class TopGenresSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;

  const TopGenresSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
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
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WrappedTypeHeading(
            text: 'YOUR TOP GENRES',
            active: active,
            palette: palette,
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.panelHigh,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < data.genres.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == data.genres.length - 1 ? 0 : 14,
                    ),
                    child: WrappedReveal(
                      active: active,
                      index: i + 1,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                icons[i % icons.length],
                                size: 20,
                                color: accents[i % accents.length],
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  data.genres[i].name,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                '${data.genres[i].pct}%',
                                style: TextStyle(
                                  color: accents[i % accents.length],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          WrappedSpringBar(
                            fraction: (data.genres[i].pct / 100).clamp(0.05, 1.0),
                            active: active,
                            color: accents[i % accents.length],
                            trackColor: palette.panel,
                            thickness: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          WrappedReveal(
            active: active,
            index: 5,
            child: Text.rich(
              TextSpan(
                style: TextStyle(color: palette.textMuted, fontSize: 13.5),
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
