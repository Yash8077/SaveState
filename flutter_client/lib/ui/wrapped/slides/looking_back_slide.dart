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

  const LookingBackSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'LOOKING BACK',
          active: active,
          palette: palette,
          onHero: true,
        ),
        const SizedBox(height: 18),
        WrappedReveal(
          active: active,
          index: 1,
          child: WrappedHeroStack(
            games: data.topGames,
            trophiesAvailable: data.hasTrophies,
            palette: palette,
            active: active,
          ),
        ),
        const SizedBox(height: 18),
        WrappedReveal(
          active: active,
          index: 2,
          child: Column(
            children: [
              Text(
                'YOU PLAYED',
                style: TextStyle(
                  color: palette.heroMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 4),
              CountUpText(
                value: data.totals.gamesPlayed,
                active: active,
                resetToken: resetToken,
                style: TextStyle(
                  color: palette.heroAccentA,
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'games this year',
                style: TextStyle(
                  color: palette.heroText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        WrappedReveal(
          active: active,
          index: 3,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: palette.heroBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.heroBorder),
            ),
            child: Text.rich(
              TextSpan(
                style: TextStyle(color: palette.heroMuted, fontSize: 13.5),
                children: [
                  const TextSpan(text: 'That includes '),
                  TextSpan(
                    text: '${data.totals.newGamesTried}',
                    style: TextStyle(
                      color: palette.heroAccentB,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const TextSpan(text: ' new titles tried!'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
