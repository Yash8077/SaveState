import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../widgets/trophy_tier.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_tokens.dart';

class TrophiesHappenedSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;

  const TrophiesHappenedSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
  });

  @override
  Widget build(BuildContext context) {
    final trophies = data.trophies;
    if (trophies == null) return const SizedBox.shrink();

    final trophyFan = SizedBox(
      width: 244,
      height: 112,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 6,
            bottom: 0,
            child: Image.asset(
              trophyTierAsset('platinum'),
              width: 92,
              height: 92,
            ),
          ),
          Positioned(
            left: 68,
            bottom: 2,
            child: Image.asset(
              trophyTierAsset('gold'),
              width: 78,
              height: 78,
            ),
          ),
          Positioned(
            left: 122,
            bottom: 4,
            child: Image.asset(
              trophyTierAsset('silver'),
              width: 68,
              height: 68,
            ),
          ),
          Positioned(
            left: 170,
            bottom: 6,
            child: Image.asset(
              trophyTierAsset('bronze'),
              width: 60,
              height: 60,
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        final counterBlock = Column(
          children: [
            Text(
              'YOU EARNED',
              style: TextStyle(
                color: palette.heroMuted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 4),
            CountUpText(
              value: trophies.total,
              active: active,
              resetToken: resetToken,
              style: TextStyle(
                color: palette.heroAccentC,
                fontSize: 64,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'of them!',
              style: TextStyle(
                color: palette.heroText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WrappedTypeHeading(
              text: 'TROPHIES HAPPENED',
              active: active,
              palette: palette,
              onHero: true,
            ),
            const SizedBox(height: 28),
            if (wide)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  WrappedReveal(active: active, index: 1, child: trophyFan),
                  const SizedBox(width: 40),
                  WrappedReveal(active: active, index: 2, child: counterBlock),
                ],
              )
            else ...[
              WrappedReveal(active: active, index: 1, child: trophyFan),
              const SizedBox(height: 22),
              WrappedReveal(active: active, index: 2, child: counterBlock),
            ],
            const SizedBox(height: 26),
            WrappedReveal(
              active: active,
              index: 3,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: palette.heroBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.heroBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: WrappedTrophyTierColors.gold,
                    ),
                    const SizedBox(width: 6),
                    Text.rich(
                      TextSpan(
                        style:
                            TextStyle(color: palette.heroMuted, fontSize: 13),
                        children: [
                          const TextSpan(
                              text: 'And your trophy level climbed to '),
                          TextSpan(
                            text: '${trophies.level}',
                            style: TextStyle(
                              color: palette.heroAccentC,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
