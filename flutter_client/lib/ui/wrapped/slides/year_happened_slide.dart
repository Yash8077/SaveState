import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class YearHappenedSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;
  final Color? accentColor;

  const YearHappenedSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final accent = accentColor ?? palette.heroAccentB;
    final lead = data.topGames.isNotEmpty ? data.topGames.first : null;

    final left = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        WrappedTypeHeading(
          text: 'WHERE YOUR ${data.year} HAPPENED',
          active: active,
          resetToken: resetToken,
          palette: palette,
          onHero: true,
          accentColor: accent,
          textAlign: desktop ? TextAlign.left : TextAlign.center,
        ),
        const SizedBox(height: 14),
        WrappedReveal(
          active: active,
          resetToken: resetToken,
          index: 1,
          child: Text(
            'Across ${data.totals.gamesPlayed} games and ${data.rhythm.daysPlayed} active days, you logged',
            textAlign: desktop ? TextAlign.left : TextAlign.center,
            style: TextStyle(
              color: palette.heroMuted,
              fontSize: desktop ? 18 : 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),
        CountUpText(
          value: data.totals.hours,
          active: active,
          resetToken: resetToken,
          style: TextStyle(
            color: accent,
            fontSize: desktop ? 144 : 108,
            fontWeight: FontWeight.w900,
            height: 0.94,
          ),
        ),
        Text(
          'hours of play',
          style: TextStyle(
            color: palette.heroText,
            fontSize: desktop ? 26 : 19,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );

    final right = lead == null
        ? const SizedBox.shrink()
        : WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 2,
            child: Container(
              width: desktop ? 300 : 210,
              height: desktop ? 390 : 270,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: accent, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WrappedPoster(
                    title: lead.title,
                    coverUrl: lead.coverUrl,
                    showTitle: false,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.9),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#1 TIME SINK',
                          style: TextStyle(
                            color: accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lead.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: desktop ? 19 : 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );

    if (desktop && lead != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: left),
          const SizedBox(width: 48),
          right,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        left,
        if (lead != null) ...[
          const SizedBox(height: 20),
          right,
        ],
      ],
    );
  }
}
