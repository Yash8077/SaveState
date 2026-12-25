import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/wrapped_demo.dart';
import '../widgets/trophy_tier.dart';
import 'wrapped_poster.dart';
import 'wrapped_share_preview.dart';

/// Unified, single-surface PlayStation-inspired Summary card styled cleanly
/// with SaveState's active palette variant (zero nested slab or navbar clash).
class WrappedShareSummaryCanvas extends StatelessWidget {
  final WrappedData data;
  final WrappedShareVariant variant;
  final bool isStory;

  const WrappedShareSummaryCanvas({
    super.key,
    required this.data,
    required this.variant,
    required this.isStory,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern();
    final active = variant;
    final lead = data.topGames.isNotEmpty ? data.topGames.first : null;
    final showTrophies = data.hasTrophies && data.trophies != null;
    final dividerColor = active.text.withValues(alpha: 0.12);

    final subParts = <String>[
      if (data.profile.joinedYear != null) 'Joined ${data.profile.joinedYear}',
      if (showTrophies && data.trophies?.level != null)
        'Level ${data.trophies!.level}',
    ];

    return AspectRatio(
      aspectRatio: isStory ? 9 / 16 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: active.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: active.border, width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (lead != null)
              ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Opacity(
                  opacity: 0.28,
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
                  stops: const [0.0, 0.42, 1.0],
                  colors: [
                    active.bg.withValues(alpha: 0.84),
                    active.cardBg.withValues(alpha: 0.90),
                    active.cardBg.withValues(alpha: 0.97),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.76, -0.92),
                  radius: 1.0,
                  colors: [
                    active.accent.withValues(alpha: 0.26),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isStory ? 18 : 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Minimal floating top row (no taped navbar!)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SAVESTATE',
                        style: TextStyle(
                          color: active.accent,
                          fontSize: isStory ? 10 : 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                        ),
                      ),
                      Text(
                        '${data.year} WRAP-UP',
                        style: TextStyle(
                          color: active.muted,
                          fontSize: isStory ? 10 : 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  // Single avatar profile row
                  Row(
                    children: [
                      _avatarCircle(active, isStory ? 38 : 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: active.text,
                                fontSize: isStory ? 14 : 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (subParts.isNotEmpty)
                              Text(
                                subParts.join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: active.muted,
                                  fontSize: isStory ? 10 : 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Clean full-width Top Game showcase (no duplicate thumbnail!)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'A SUMMARY OF YOUR YEAR',
                        style: TextStyle(
                          color: active.muted,
                          fontSize: isStory ? 9 : 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (lead != null)
                        AspectRatio(
                          aspectRatio: isStory ? 16 / 11 : 2.15,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WrappedPoster(
                                  title: lead.title,
                                  coverUrl: lead.coverUrl,
                                  showTitle: false,
                                ),
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: [0.0, 0.48, 0.76, 1.0],
                                      colors: [
                                        Color(0x10000000),
                                        Colors.transparent,
                                        Color(0xAD000000),
                                        Color(0xF0000000),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 11,
                                  right: 11,
                                  bottom: 10,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text(
                                              'YOUR TOP GAME',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 8,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 1.1,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              lead.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: isStory ? 12.5 : 10.5,
                                                fontWeight: FontWeight.w900,
                                                height: 1.15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${lead.hours}h',
                                        style: TextStyle(
                                          color: active.accent,
                                          fontSize: isStory ? 18 : 14,
                                          fontWeight: FontWeight.w900,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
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
                  ),
                  // Stat rows directly on unified surface
                  Column(
                    children: [
                      _statRow(
                        active,
                        Icons.sports_esports_rounded,
                        'Games Played',
                        fmt.format(data.totals.gamesPlayed),
                        isStory,
                      ),
                      if (showTrophies) ...[
                        Divider(color: dividerColor, height: 1),
                        _statRow(
                          active,
                          Icons.emoji_events_rounded,
                          'Total Trophies',
                          fmt.format(data.trophies!.total),
                          isStory,
                        ),
                      ],
                      Divider(color: dividerColor, height: 1),
                      _statRow(
                        active,
                        Icons.schedule_rounded,
                        'Hours Played',
                        fmt.format(data.totals.hours),
                        isStory,
                      ),
                      if (isStory) ...[
                        Divider(color: dividerColor, height: 1),
                        _statRow(
                          active,
                          Icons.local_fire_department_rounded,
                          'Active Days',
                          fmt.format(data.rhythm.daysPlayed),
                          isStory,
                        ),
                      ],
                    ],
                  ),
                  if (isStory && showTrophies) ...[
                    Divider(color: dividerColor, height: 1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _inlineTier(
                          active,
                          fmt,
                          'platinum',
                          data.trophies!.platinum,
                        ),
                        _inlineTier(active, fmt, 'gold', data.trophies!.gold),
                        _inlineTier(
                          active,
                          fmt,
                          'silver',
                          data.trophies!.silver,
                        ),
                        _inlineTier(
                          active,
                          fmt,
                          'bronze',
                          data.trophies!.bronze,
                        ),
                      ],
                    ),
                  ],
                  Center(
                    child: Text(
                      'made with SaveState',
                      style: TextStyle(
                        color: active.muted,
                        fontSize: isStory ? 9.5 : 8.5,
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

  Widget _avatarCircle(WrappedShareVariant active, double size) {
    final raw = data.profile.avatarAsset.trim();
    final letter = data.profile.name.isNotEmpty
        ? data.profile.name.trim()[0].toUpperCase()
        : 'S';
    final fallback = ColoredBox(
      color: active.chipBg,
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            color: active.chipText,
            fontSize: size * 0.44,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );

    Widget img;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      img = Image.network(
        raw,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else if (raw.startsWith('/')) {
      img = Image.asset(
        'assets$raw',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else {
      img = fallback;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: active.accent, width: 1.6),
      ),
      clipBehavior: Clip.antiAlias,
      child: img,
    );
  }

  Widget _statRow(
    WrappedShareVariant active,
    IconData icon,
    String label,
    String value,
    bool isStory,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isStory ? 6 : 4),
      child: Row(
        children: [
          Icon(icon, size: isStory ? 14 : 12, color: active.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: active.muted,
                fontSize: isStory ? 11 : 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: active.text,
              fontSize: isStory ? 14 : 12,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inlineTier(
    WrappedShareVariant active,
    NumberFormat fmt,
    String tier,
    int count,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrophyTierIcon(
          type: tier,
          size: 20,
          graded: false,
          shrinkWrapWidth: true,
        ),
        const SizedBox(width: 5),
        Text(
          fmt.format(count),
          style: TextStyle(
            color: active.text,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
