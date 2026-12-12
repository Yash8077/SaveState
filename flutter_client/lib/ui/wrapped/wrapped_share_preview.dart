import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/wrapped_demo.dart';
import '../../models/wrapped_derived.dart';
import '../widgets/trophy_tier.dart';
import 'wrapped_palette.dart';
import 'wrapped_poster.dart';

class WrappedShareVariant {
  final String label;
  final Color bg;
  final Color cardBg;
  final Color border;
  final Color accent;
  final Color accentAlt;
  final Color text;
  final Color muted;
  final Color chipBg;
  final Color chipText;

  const WrappedShareVariant({
    required this.label,
    required this.bg,
    required this.cardBg,
    required this.border,
    required this.accent,
    required this.accentAlt,
    required this.text,
    required this.muted,
    required this.chipBg,
    required this.chipText,
  });
}

List<WrappedShareVariant> buildWrappedShareVariants(WrappedPalette p) => [
      WrappedShareVariant(
        label: 'Primary',
        bg: p.introBg,
        cardBg: p.heroBg,
        border: p.heroBorder,
        accent: p.heroAccentA,
        accentAlt: p.heroAccentB,
        text: p.heroText,
        muted: p.heroMuted,
        chipBg: p.accentA,
        chipText: p.onAccentA,
      ),
      WrappedShareVariant(
        label: 'Editorial',
        bg: p.panelHigh,
        cardBg: p.panel,
        border: p.border,
        accent: p.accentB,
        accentAlt: p.accentC,
        text: p.text,
        muted: p.textMuted,
        chipBg: p.accentB,
        chipText: p.onAccentB,
      ),
      WrappedShareVariant(
        label: 'Signal',
        bg: p.heroBg,
        cardBg: p.introBg,
        border: p.heroAccentC,
        accent: p.heroAccentC,
        accentAlt: p.heroAccentA,
        text: p.heroText,
        muted: p.heroMuted,
        chipBg: p.accentC,
        chipText: p.onAccentC,
      ),
    ];

class WrappedSharePreviewCanvas extends StatelessWidget {
  final WrappedData data;
  final WrappedShareVariant variant;
  final bool isStory;

  const WrappedSharePreviewCanvas({
    super.key,
    required this.data,
    required this.variant,
    required this.isStory,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern();
    final active = variant;
    final posters = data.topGames.take(isStory ? 5 : 4).toList();
    final lead = posters.isNotEmpty ? posters.first : null;
    final showTrophies = data.hasTrophies && data.trophies != null;

    return AspectRatio(
      aspectRatio: isStory ? 9 / 16 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: active.bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: active.border, width: 1.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (lead != null)
              ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Opacity(
                  opacity: 0.42,
                  child: WrappedPoster(
                    title: lead.title,
                    coverUrl: lead.coverUrl,
                    showTitle: false,
                  ),
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    active.cardBg.withValues(alpha: 0.85),
                    active.bg.withValues(alpha: 0.82),
                    active.cardBg.withValues(alpha: 0.94),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isStory ? 18 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _badge(
                            'SAVESTATE ${data.year}',
                            active.chipBg,
                            active.chipBg,
                            active.chipText,
                          ),
                          if (data.genres.isNotEmpty)
                            _badge(
                              '${data.genres.first.name.toUpperCase()} YEAR',
                              active.cardBg.withValues(alpha: 0.8),
                              active.accentAlt,
                              active.accentAlt,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${data.profile.name}\'s ${data.year} Wrap-Up',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: active.text,
                          fontSize: isStory ? 18 : 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HOURS PLAYED',
                        style: TextStyle(
                          color: active.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        fmt.format(data.totals.hours),
                        style: TextStyle(
                          color: active.accent,
                          fontSize: isStory ? 54 : 44,
                          fontWeight: FontWeight.w900,
                          height: 0.95,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _chip(active, '${data.rhythm.daysPlayed} days played'),
                          _chip(active, streakLabel(data.rhythm.longestStreak)),
                          _chip(active, '${data.totals.gamesPlayed} games'),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < posters.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 3 / 4,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: i == 0 ? active.accent : active.border,
                                  width: i == 0 ? 1.5 : 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: WrappedPoster(
                                title: posters[i].title,
                                coverUrl: posters[i].coverUrl,
                                compact: true,
                                showTitle: false,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final g in data.genres.take(3))
                        _badge(
                          '${g.name} · ${g.pct}%',
                          active.cardBg.withValues(alpha: 0.8),
                          active.accentAlt,
                          active.text,
                        ),
                    ],
                  ),
                  if (showTrophies)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _tierChip(active, fmt, 'platinum', data.trophies!.platinum),
                        _tierChip(active, fmt, 'gold', data.trophies!.gold),
                        _tierChip(active, fmt, 'silver', data.trophies!.silver),
                        _tierChip(active, fmt, 'bronze', data.trophies!.bronze),
                      ],
                    ),
                  Center(
                    child: Text(
                      'made with SaveState',
                      style: TextStyle(
                        color: active.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color bg, Color border, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.7,
          ),
        ),
      );

  Widget _chip(WrappedShareVariant v, String label) => _badge(
        label,
        v.cardBg.withValues(alpha: 0.82),
        v.border,
        v.text,
      );

  Widget _tierChip(
    WrappedShareVariant v,
    NumberFormat fmt,
    String tier,
    int count,
  ) =>
      Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: v.cardBg.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: v.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TrophyTierIcon(
                type: tier,
                size: 20,
                graded: false,
                shrinkWrapWidth: true,
              ),
              const SizedBox(height: 2),
              Text(
                fmt.format(count),
                style: TextStyle(
                  color: v.text,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      );
}
