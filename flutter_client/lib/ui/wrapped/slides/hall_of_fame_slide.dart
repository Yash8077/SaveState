import 'package:flutter/material.dart';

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

  const HallOfFameSlide({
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
    final accent = accentColor ?? palette.accentB;
    final cardW = desktop ? 188.0 : 138.0;
    final posterH = desktop ? 248.0 : 182.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR TOP GAME HALL OF FAME',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
        ),
        const SizedBox(height: 24),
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
                child: SizedBox(
                  width: cardW,
                  child: Column(
                    children: [
                      Container(
                        width: cardW,
                        height: posterH,
                        decoration: BoxDecoration(
                          color: palette.panelHigh,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: i == 0 ? accent : palette.border,
                            width: i == 0 ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Expanded(
                              child: WrappedPoster(
                                title: data.hallOfFame[i].title,
                                coverUrl: data.hallOfFame[i].coverUrl,
                                showTitle: false,
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                              color: i == 0 ? accent : palette.panel,
                              child: Text(
                                '${data.hallOfFame[i].year}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: i == 0
                                      ? palette.onAccentA
                                      : palette.text,
                                  fontSize: desktop ? 14 : 12,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data.hallOfFame[i].title,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: desktop ? 14.5 : 12.5,
                          fontWeight: FontWeight.w800,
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
            resetToken: resetToken,
            index: data.hallOfFame.length + 1,
            child: Text(
              'Track record since ${data.profile.joinedYear}.',
              style: TextStyle(
                color: palette.textMuted,
                fontSize: desktop ? 16 : 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
