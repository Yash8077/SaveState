import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../../models/wrapped_derived.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';

class MostPlayedSlide extends StatelessWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;
  final Color? accentColor;

  const MostPlayedSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final games = data.topGames;
    if (games.isEmpty) return const SizedBox.shrink();
    final mq = MediaQuery.of(context);
    final screenW = mq.size.width;
    final desktop = screenW >= 900;
    final availH =
        (mq.size.height - mq.padding.top - mq.padding.bottom - 84.0)
            .clamp(380.0, 960.0);
    final compactDesktop = desktop && availH < 660;
    final accent = accentColor ?? palette.accentA;
    final lead = games.first;
    final rest = games.skip(1).toList();
    final leadPct = lead.pctOfTotal > 0
        ? lead.pctOfTotal
        : computeSharePct(lead.hours, data.totals.hours);
    // Size desktop hero dynamically to viewport height so landscape tablets never trap vertical swipe.
    final desktopHeroImgH = (availH - (compactDesktop ? 196.0 : 216.0))
        .clamp(220.0, 390.0);
    final heroWidth = desktop
        ? (desktopHeroImgH * 0.92).clamp(270.0, 360.0)
        : math.min(screenW - 32, 420.0);
    final heroAspect =
        desktop ? (heroWidth / desktopHeroImgH) : (16 / 8.8);

    final heroCard = SizedBox(
      width: heroWidth,
      child: WrappedReveal(
        active: active,
        resetToken: resetToken,
        index: 1,
        child: Container(
          decoration: BoxDecoration(
            color: palette.panelHigh,
            borderRadius: BorderRadius.circular(desktop ? 24 : 20),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(desktop ? 24 : 20),
            border: Border.all(color: palette.border, width: 1.2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(desktop ? 24 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              AspectRatio(
                // Viewport-aware hero on tablet/desktop & compact hero on phone prevent scroll traps.
                aspectRatio: heroAspect,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    WrappedPoster(
                      title: lead.title,
                      coverUrl: lead.coverUrl,
                      showTitle: false,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '#1 MOST PLAYED',
                          style: TextStyle(
                            color: palette.onAccentA,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  desktop ? 16 : 14,
                  compactDesktop ? 12 : (desktop ? 16 : 10),
                  desktop ? 16 : 14,
                  compactDesktop ? 12 : (desktop ? 16 : 10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lead.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: compactDesktop ? 20 : (desktop ? 22 : 16),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: desktop ? 4 : 2),
                    Row(
                      children: [
                        CountUpText(
                          value: lead.hours,
                          active: active,
                          resetToken: resetToken,
                          suffix: ' hours',
                          style: TextStyle(
                            color: accent,
                            fontSize: compactDesktop ? 19 : (desktop ? 21 : 15),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$leadPct% of ${data.year}',
                          style: TextStyle(
                            color: palette.textMuted,
                            fontSize: desktop ? 14 : 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            ),
          ),
        ),
      ),
    );

    final listRows = Column(
      children: [
        for (var i = 0; i < rest.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == rest.length - 1 ? 0 : (desktop ? 10 : 6),
            ),
            child: WrappedReveal(
              active: active,
              resetToken: resetToken,
              index: i + 2,
              child: _runnerUpRow(rest[i], desktop, compactDesktop, accent),
            ),
          ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WrappedTypeHeading(
          text: 'YOUR MOST-PLAYED GAMES',
          active: active,
          resetToken: resetToken,
          palette: palette,
          accentColor: accent,
        ),
        SizedBox(height: desktop ? 22 : 12),
        if (desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              heroCard,
              const SizedBox(width: 36),
              Expanded(child: listRows),
            ],
          )
        else ...[
          heroCard,
          const SizedBox(height: 10),
          listRows,
        ],
      ],
    );
  }

  Widget _runnerUpRow(
    WrappedTopGame g,
    bool desktop,
    bool compactDesktop,
    Color accent,
  ) {
    final pct = g.pctOfTotal > 0
        ? g.pctOfTotal
        : computeSharePct(g.hours, data.totals.hours);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: desktop ? 14 : 10,
        vertical: compactDesktop ? 10 : (desktop ? 14 : 7),
      ),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(desktop ? 16 : 14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: desktop ? 28 : 22,
            child: Text(
              '${g.rank}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: accent,
                fontSize: desktop ? 20 : 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: desktop ? 64 : 40,
            height: desktop ? 64 : 40,
            child: WrappedPoster(
              title: g.title,
              coverUrl: g.coverUrl,
              compact: true,
              showTitle: false,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        g.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: desktop ? 16 : 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${g.hours}h',
                      style: TextStyle(
                        color: palette.textMuted,
                        fontSize: desktop ? 14.5 : 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                WrappedSpringBar(
                  fraction: (pct / 30).clamp(0.08, 1.0),
                  active: active,
                  resetToken: resetToken,
                  color: accent,
                  trackColor: palette.panelHigh,
                  thickness: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
