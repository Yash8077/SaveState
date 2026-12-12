import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_fx.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';

class LookingBackSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;
  final Color? accentColor;

  const LookingBackSlide({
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
    final accent = accentColor ?? palette.heroAccentA;
    final newCount = data.totals.newGamesTried;

    final heroPanel = Column(
      crossAxisAlignment:
          desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        WrappedTypeHeading(
          text: 'LOOKING BACK AT ${data.year}',
          active: active,
          resetToken: resetToken,
          palette: palette,
          onHero: true,
          accentColor: accent,
          textAlign: desktop ? TextAlign.left : TextAlign.center,
        ),
        const SizedBox(height: 16),
        WrappedReveal(
          active: active,
          resetToken: resetToken,
          index: 1,
          child: Text(
            'You jumped into',
            style: TextStyle(
              color: palette.heroMuted,
              fontSize: desktop ? 21 : 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        CountUpText(
          value: data.totals.gamesPlayed,
          active: active,
          resetToken: resetToken,
          style: TextStyle(
            color: accent,
            fontSize: desktop ? 116 : 84,
            fontWeight: FontWeight.w900,
            height: 0.96,
          ),
        ),
        Text(
          'games',
          style: TextStyle(
            color: palette.heroText,
            fontSize: desktop ? 28 : 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 18),
        WrappedReveal(
          active: active,
          resetToken: resetToken,
          index: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: palette.heroBg.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.heroBorder),
            ),
            child: Column(
              crossAxisAlignment: desktop
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Text(
                  newCount > 0
                      ? 'Including $newCount new adventures tried for the first time.'
                      : 'Every game brought a different pace.',
                  textAlign: desktop ? TextAlign.left : TextAlign.center,
                  style: TextStyle(
                    color: palette.heroText,
                    fontSize: desktop ? 16 : 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    final heroStack = WrappedHeroStack(
      games: data.topGames,
      trophiesAvailable: data.hasTrophies,
      palette: palette,
      active: active,
      accentColor: accent,
    );

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 6, child: heroPanel),
          const SizedBox(width: 48),
          Expanded(flex: 5, child: Center(child: heroStack)),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        heroPanel,
        const SizedBox(height: 22),
        heroStack,
      ],
    );
  }
}
