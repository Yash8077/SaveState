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
  final Color? accentColor;

  const TrophiesHappenedSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final trophies = data.trophies;
    if (trophies == null || !data.hasTrophies) return const SizedBox.shrink();
    final screenW = MediaQuery.sizeOf(context).width;
    final desktop = screenW >= 900;
    final accent = accentColor ?? palette.heroAccentC;

    // Stepped overlapping fan matching the PlayStation reference (shared flat bottom baseline).
    final k = desktop ? (screenW < 1100 ? 1.24 : 1.44) : 1.0;
    Widget steppedTrophy(String tier, double height, double left) => Positioned(
          left: left * k,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: WrappedTrophyTierColors.forTier(tier)
                      .withValues(alpha: tier == 'platinum' ? 0.36 : 0.22),
                  blurRadius: 24 * k,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: TrophyTierIcon(
              type: tier,
              size: height * k,
              graded: false,
              shrinkWrapWidth: true,
            ),
          ),
        );

    final fan = SizedBox(
      width: 288 * k,
      height: 158 * k,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          steppedTrophy('bronze', 92, 208),
          steppedTrophy('silver', 108, 146),
          steppedTrophy('gold', 128, 74),
          steppedTrophy('platinum', 152, 0),
        ],
      ),
    );

    final counter = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          'You earned',
          style: TextStyle(
            color: palette.heroMuted,
            fontSize: desktop ? 21 : 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        CountUpText(
          value: trophies.total,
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
          'trophies!',
          style: TextStyle(
            color: palette.heroText,
            fontSize: desktop ? 28 : 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'TROPHIES EARNED',
          active: active,
          resetToken: resetToken,
          palette: palette,
          onHero: true,
          accentColor: accent,
        ),
        const SizedBox(height: 28),
        if (desktop)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              WrappedReveal(
                active: active,
                resetToken: resetToken,
                index: 1,
                child: fan,
              ),
              const SizedBox(width: 48),
              WrappedReveal(
                active: active,
                resetToken: resetToken,
                index: 2,
                child: counter,
              ),
            ],
          )
        else ...[
          WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 1,
            child: fan,
          ),
          const SizedBox(height: 22),
          WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 2,
            child: counter,
          ),
        ],
        if (trophies.level != null) ...[
          const SizedBox(height: 28),
          WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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
                    size: 18,
                    color: WrappedTrophyTierColors.gold,
                  ),
                  const SizedBox(width: 8),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        color: palette.heroMuted,
                        fontSize: desktop ? 16 : 13.5,
                      ),
                      children: [
                        const TextSpan(text: 'Trophy level: '),
                        TextSpan(
                          text: '${trophies.level}',
                          style: TextStyle(
                            color: accent,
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
      ],
    );
  }
}
