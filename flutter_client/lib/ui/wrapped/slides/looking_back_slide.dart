import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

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
    final mq = MediaQuery.of(context);
    final desktop = mq.size.width >= 900;
    final availH =
        (mq.size.height - mq.padding.top - mq.padding.bottom - 84.0)
            .clamp(380.0, 960.0);
    final accent = accentColor ?? palette.heroAccentA;
    final newCount = data.totals.newGamesTried;
    final mosaic = lookingBackMosaic(data, 15);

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
          index: 0,
          fadeOnly: true,
          child: Column(
            crossAxisAlignment:
                desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Text(
                'You jumped into',
                style: TextStyle(
                  color: palette.heroMuted,
                  fontSize: desktop ? 21 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              CountUpText(
                value: data.totals.gamesPlayed,
                active: active,
                resetToken: resetToken,
                style: TextStyle(
                  color: accent,
                  fontSize: desktop ? (mq.size.width < 1100 ? 96 : 116) : 84,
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
            ],
          ),
        ),
        if (newCount != null) ...[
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
                        ? (newCount >= data.totals.gamesPlayed
                            ? 'All $newCount were brand new this year.'
                            : 'Including $newCount new adventures tried for the first time.')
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
      ],
    );

    final cols = mosaic.length <= 5 ? mosaic.length.clamp(1, 5).toInt() : 5;
    final gap = desktop ? 10.0 : 6.0;
    final mosaicGrid = WrappedReveal(
      active: active,
      resetToken: resetToken,
      index: 0,
      fadeOnly: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: desktop
              ? math.min(600.0, (availH - 40.0) * 1.24).clamp(360.0, 600.0)
              : 420,
        ),
        child: LayoutBuilder(
          builder: (_, box) {
            final tileW = (box.maxWidth - gap * (cols - 1)) / cols;
            final tileH = tileW / 0.75;
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var idx = 0; idx < mosaic.length; idx++)
                  SizedBox(
                    width: tileW,
                    height: tileH,
                    child: WrappedReveal(
                      active: active,
                      resetToken: resetToken,
                      index: idx % 5,
                      fadeOnly: true,
                      child: Tooltip(
                        message: mosaic[idx].title,
                        child: Material(
                          color: palette.heroBg,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              final item = mosaic[idx];
                              final id = item.catalogId;
                              if (id != null && id.isNotEmpty) {
                                context.push('/game/$id');
                              } else {
                                // Use go() because /discover lives inside ShellRoute while /wrapped is on _rootKey.
                                final q = item.title
                                    .replaceAll(RegExp(r'[™®]'), '')
                                    .trim();
                                context.go('/discover?q=${Uri.encodeComponent(q)}');
                              }
                            },
                            child: Container(
                              foregroundDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                              child: WrappedPoster(
                                title: mosaic[idx].title,
                                coverUrl: mosaic[idx].coverUrl,
                                compact: true,
                                showTitle: false,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 7, child: Center(child: mosaicGrid)),
          const SizedBox(width: 44),
          Expanded(flex: 5, child: heroPanel),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mosaicGrid,
        const SizedBox(height: 22),
        heroPanel,
      ],
    );
  }
}
