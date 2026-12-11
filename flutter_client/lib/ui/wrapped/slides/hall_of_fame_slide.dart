import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class HallOfFameSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;

  const HallOfFameSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR TOP GAME HALL OF FAME',
          active: active,
          palette: palette,
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < data.hallOfFame.length; i++)
              WrappedReveal(
                active: active,
                index: i + 1,
                child: Container(
                  width: 96,
                  decoration: BoxDecoration(
                    color: palette.panelHigh,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: palette.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: WrappedPoster(
                          title: data.hallOfFame[i].title,
                          coverUrl: data.hallOfFame[i].coverUrl,
                          compact: true,
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        color: palette.accentA,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '${data.hallOfFame[i].year}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.onAccentA,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (data.profile.joinedYear != null) ...[
          const SizedBox(height: 22),
          WrappedReveal(
            active: active,
            index: data.hallOfFame.length + 1,
            child: Text.rich(
              TextSpan(
                style: TextStyle(color: palette.textMuted, fontSize: 13.5),
                children: [
                  const TextSpan(text: 'Prior-year champions on record since '),
                  TextSpan(
                    text: '${data.profile.joinedYear}',
                    style: TextStyle(
                      color: palette.accentA,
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
      ],
    );
  }
}
