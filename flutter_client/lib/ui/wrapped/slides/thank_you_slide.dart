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

    final headerBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        WrappedTypeHeading(
          text: 'THANK YOU',
          active: active,
          resetToken: resetToken,
          palette: palette,
          onHero: true,
          accentColor: accent,
          textAlign: desktop ? TextAlign.left : TextAlign.center,
        ),
        SizedBox(height: desktop ? 8 : 3),
        Text(
          desktop
              ? 'Every hour from your ${data.year} log, ready to save or copy.'
              : 'Your ${data.year} log, ready to save or share.',
          maxLines: desktop ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          textAlign: desktop ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            color: palette.heroMuted,
            fontSize: desktop ? 16 : 12.5,
          ),
        ),
      ],
    );

    final bottomRow = desktop
        ? Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: WrappedMotionTokens.minTapTarget,
                  minHeight: WrappedMotionTokens.minTapTarget,
                ),
                child: OutlinedButton.icon(
                  onPressed: onReplay,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.heroText,
                    side: BorderSide(color: palette.heroBorder),
                  ),
                  icon: const Icon(Icons.replay_rounded, size: 16),
                  label: const Text('Replay'),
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
          )
        : null;

    return WrappedReveal(
      active: active,
      resetToken: resetToken,
      index: 0,
      fadeOnly: true,
      child: WrappedShareCard(
        data: data,
        palette: palette,
        headerSlot: headerBlock,
        bottomSlot: bottomRow,
        onReplayMobile: desktop ? null : onReplay,
        onBackMobile: desktop ? null : onBack,
      ),
    );
  }
}
