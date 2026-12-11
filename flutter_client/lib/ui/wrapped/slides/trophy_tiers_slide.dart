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

  const TrophyTiersSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
  });

  @override
  Widget build(BuildContext context) {
    final t = data.trophies;
    if (t == null) return const SizedBox.shrink();

    final platBlock = WrappedReveal(
      active: active,
      index: 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        decoration: BoxDecoration(
          color: palette.panelHigh,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          children: [
            Image.asset(trophyTierAsset('platinum'), width: 92, height: 92),
            const SizedBox(height: 8),
            CountUpText(
              value: t.platinum,
              prefix: '+',
              active: active,
              resetToken: resetToken,
              style: const TextStyle(
                color: WrappedTrophyTierColors.platinum,
                fontSize: 44,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'Platinum',
              style: TextStyle(color: palette.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );

    final tiers = [
      ('gold', 'Gold', t.gold),
      ('silver', 'Silver', t.silver),
      ('bronze', 'Bronze', t.bronze),
    ];

    final listBlock = Column(
      children: [
        for (var i = 0; i < tiers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: WrappedReveal(
              active: active,
              index: i + 2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: palette.panel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      trophyTierAsset(tiers[i].$1),
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CountUpText(
                          value: tiers[i].$3,
                          prefix: '+',
                          active: active,
                          resetToken: resetToken,
                          style: TextStyle(
                            color: WrappedTrophyTierColors.forTier(tiers[i].$1),
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          tiers[i].$2,
                          style: TextStyle(
                            color: palette.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WrappedTypeHeading(
                text: 'YOU EARNED THEM',
                active: active,
                palette: palette,
              ),
              const SizedBox(height: 26),
              if (wide)
                Row(
                  children: [
                    Expanded(child: platBlock),
                    const SizedBox(width: 24),
                    Expanded(child: listBlock),
                  ],
                )
              else ...[
                platBlock,
                const SizedBox(height: 18),
                listBlock,
              ],
              const SizedBox(height: 14),
              WrappedReveal(
                active: active,
                index: 5,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(color: palette.textMuted, fontSize: 13.5),
                    children: [
                      const TextSpan(text: 'Your trophy collection grew by '),
                      TextSpan(
                        text: '${t.growthPct}%',
                        style: TextStyle(
                          color: palette.accentC,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const TextSpan(text: ' this year.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
