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
          horizontal: desktop ? 32 : 24,
          vertical: desktop ? 26 : 18,
        ),
        decoration: BoxDecoration(
          color: palette.panelHigh,
          borderRadius: BorderRadius.circular(24),
          gradient: desktop
              ? RadialGradient(
                  center: const Alignment(-0.32, 0),
                  radius: 1.15,
                  colors: [
                    WrappedTrophyTierColors.platinum.withValues(alpha: 0.14),
                    palette.panelHigh,
                  ],
                )
              : null,
          border: Border.all(
            color: WrappedTrophyTierColors.platinum.withValues(alpha: 0.45),
            width: 1.4,
          ),
        ),
        child: desktop
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: WrappedTrophyTierColors.platinum
                              .withValues(alpha: 0.28),
                          blurRadius: 28,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const TrophyTierIcon(
                      type: 'platinum',
                      size: 108,
                      graded: false,
                      shrinkWrapWidth: true,
                    ),
                  ),
                  const SizedBox(width: 28),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountUpText(
                        value: t.platinum,
                        active: active,
                        resetToken: resetToken,
                        style: const TextStyle(
                          color: WrappedTrophyTierColors.platinum,
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                          height: 0.96,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'PLATINUM',
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Column(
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
                    active: active,
                    resetToken: resetToken,
                    style: const TextStyle(
                      color: WrappedTrophyTierColors.platinum,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Platinum',
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 14,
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

    Widget tierCard((String, String, int, Color) tier) => Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: desktop ? 16 : 10,
            vertical: desktop ? 22 : 16,
          ),
          decoration: BoxDecoration(
            color: palette.panelHigh,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: desktop
                  ? tier.$4.withValues(alpha: 0.30)
                  : palette.border,
              width: desktop ? 1.2 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TrophyTierIcon(
                type: tier.$1,
                size: desktop ? 74 : 64,
                graded: false,
                shrinkWrapWidth: true,
              ),
              SizedBox(height: desktop ? 12 : 10),
              CountUpText(
                value: tier.$3,
                active: active,
                resetToken: resetToken,
                style: TextStyle(
                  color: tier.$4,
                  fontSize: desktop ? 30 : 20,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desktop ? tier.$2.toUpperCase() : tier.$2,
                style: TextStyle(
                  color: palette.textMuted,
                  fontSize: desktop ? 12.5 : 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: desktop ? 1.1 : 0,
                ),
              ),
            ],
          ),
        );

    final threeUp = WrappedReveal(
      active: active,
      resetToken: resetToken,
      index: 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < tiers.length; i++) ...[
            if (i > 0) SizedBox(width: desktop ? 14 : 10),
            if (desktop)
              Expanded(child: tierCard(tiers[i]))
            else
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: tierCard(tiers[i]),
                ),
              ),
          ],
        ],
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: desktop ? 720 : 540),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WrappedTypeHeading(
            text: 'YOUR TROPHY BREAKDOWN',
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
                  const TextSpan(text: ' trophies earned this year'),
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
