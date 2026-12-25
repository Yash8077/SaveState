import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../widgets/trophy_tier.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_tokens.dart';

class TrophyTiersSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;
  final Color? accentColor;

  const TrophyTiersSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = data.trophies;
    if (t == null || !data.hasTrophies) return const SizedBox.shrink();
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final accent = accentColor ?? palette.accentC;

    final platHero = WrappedReveal(
      active: active,
      resetToken: resetToken,
      index: 1,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: desktop ? 24 : 18,
        ),
        decoration: BoxDecoration(
          color: palette.panelHigh,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: WrappedTrophyTierColors.platinum.withValues(alpha: 0.45),
            width: 1.4,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TrophyTierIcon(
              type: 'platinum',
              size: 88,
              graded: false,
              shrinkWrapWidth: true,
            ),
            const SizedBox(height: 12),
            CountUpText(
              value: t.platinum,
              prefix: '+',
              active: active,
              resetToken: resetToken,
              style: TextStyle(
                color: WrappedTrophyTierColors.platinum,
                fontSize: desktop ? 48 : 38,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Platinum',
              style: TextStyle(
                color: palette.text,
                fontSize: desktop ? 16 : 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );

    final tiers = [
      ('gold', 'Gold', t.gold, WrappedTrophyTierColors.gold),
      ('silver', 'Silver', t.silver, WrappedTrophyTierColors.silver),
      ('bronze', 'Bronze', t.bronze, WrappedTrophyTierColors.bronze),
    ];

    final threeUp = WrappedReveal(
      active: active,
      resetToken: resetToken,
      index: 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < tiers.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: desktop ? 180 : 140),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: palette.panelHigh,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TrophyTierIcon(
                        type: tiers[i].$1,
                        size: 64,
                        graded: false,
                        shrinkWrapWidth: true,
                      ),
                      const SizedBox(height: 10),
                      CountUpText(
                        value: tiers[i].$3,
                        prefix: '+',
                        active: active,
                        resetToken: resetToken,
                        style: TextStyle(
                          color: tiers[i].$4,
                          fontSize: desktop ? 24 : 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tiers[i].$2,
                        style: TextStyle(
                          color: palette.textMuted,
                          fontSize: desktop ? 13.5 : 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: desktop ? 640 : 540),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WrappedTypeHeading(
            text: 'YOU EARNED THEM',
            active: active,
            resetToken: resetToken,
            palette: palette,
            accentColor: accent,
          ),
          const SizedBox(height: 22),
          platHero,
          const SizedBox(height: 14),
          threeUp,
          const SizedBox(height: 18),
          WrappedReveal(
            active: active,
            resetToken: resetToken,
            index: 3,
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  color: palette.textMuted,
                  fontSize: desktop ? 16 : 13.5,
                ),
                children: [
                  const TextSpan(text: 'Every tier counts toward your '),
                  TextSpan(
                    text: '${t.total}',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const TextSpan(text: ' tracked trophies'),
                  if (t.growthPct != null && t.growthPct! > 0) ...[
                    const TextSpan(text: ' · Collection grew '),
                    TextSpan(
                      text: '${t.growthPct!.round()}%',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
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
