import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_share_card.dart';
import '../wrapped_tokens.dart';

class ThankYouSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final VoidCallback onReplay;
  final VoidCallback onBack;
  final Color? accentColor;
  final String resetToken;

  const ThankYouSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.onReplay,
    required this.onBack,
    this.accentColor,
    this.resetToken = '',
  });

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final accent = accentColor ?? palette.heroAccentC;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'THANK YOU',
          active: active,
          resetToken: resetToken,
          palette: palette,
          onHero: true,
          accentColor: accent,
        ),
        const SizedBox(height: 8),
        WrappedReveal(
          active: active,
          resetToken: resetToken,
          index: 1,
          child: Text(
            'Every hour from your ${data.year} log, ready to save or share.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.heroMuted,
              fontSize: desktop ? 16 : 13.5,
            ),
          ),
        ),
        const SizedBox(height: 18),
        WrappedReveal(
          active: active,
          resetToken: resetToken,
          index: 2,
          child: WrappedShareCard(data: data, palette: palette),
        ),
        const SizedBox(height: 20),
        WrappedReveal(
          active: active,
          resetToken: resetToken,
          index: 3,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: WrappedMotionTokens.minTapTarget,
                  minHeight: WrappedMotionTokens.minTapTarget,
                ),
                child: FilledButton.icon(
                  onPressed: onReplay,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.heroBg,
                    foregroundColor: palette.heroText,
                    side: BorderSide(color: palette.heroBorder),
                  ),
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: const Text('Replay from start'),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: WrappedMotionTokens.minTapTarget,
                  minHeight: WrappedMotionTokens.minTapTarget,
                ),
                child: OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.heroText,
                    side: BorderSide(color: palette.heroBorder),
                  ),
                  child: const Text('Back to Stats'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
