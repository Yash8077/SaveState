import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/wrapped_demo.dart';
import '../widgets/trophy_tier.dart';
import 'wrapped_poster.dart';
import 'wrapped_share_preview.dart';

/// PlayStation-style "A Summary of Your Year" card re-skinned in SaveState's
/// active Wrap-Up variant palette (Dynamic or Classic PS, Primary/Editorial/Signal).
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

    final subParts = <String>[
      if (data.profile.joinedYear != null) 'Joined ${data.profile.joinedYear}',
      if (showTrophies && data.trophies?.level != null)
        'Level ${data.trophies!.level}',
    ];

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
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.75, -0.78),
                  radius: 0.9,
                  colors: [
                    active.accent.withValues(alpha: 0.24),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.78, 0.78),
                  radius: 0.85,
                  colors: [
                    active.accentAlt.withValues(alpha: 0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top header bar
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isStory ? 14 : 12,
                    vertical: isStory ? 9 : 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        active.cardBg.withValues(alpha: 0.94),
                        Color.lerp(active.cardBg, active.accent, 0.26)!,
                      ],
                    ),
                    border: Border(bottom: BorderSide(color: active.border)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: active.chipBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'SAVESTATE',
                          style: TextStyle(
                            color: active.chipText,
                            fontSize: isStory ? 8.5 : 7.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Text(
                        '${data.year} WRAP-UP',
                        style: TextStyle(
                          color: active.text,
                          fontSize: isStory ? 12 : 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.9,
                        ),
                      ),
                      _avatarCircle(active, isStory ? 24 : 20, active.accent),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(isStory ? 12 : 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'A SUMMARY OF YOUR YEAR',
                          style: TextStyle(
                            color: active.text,
                            fontSize: isStory ? 11.5 : 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(height: isStory ? 8 : 6),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(isStory ? 12 : 10),
                            decoration: BoxDecoration(
                              color: active.cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: active.border),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                stops: const [0.0, 0.35],
                                colors: [
                                  Color.lerp(active.cardBg, active.accentAlt, 0.14)!,
                                  active.cardBg,
                                ],
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Profile strip
                                Row(
                                  children: [
                                    _avatarCircle(
                                      active,
                                      isStory ? 34 : 28,
                                      active.accentAlt,
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            data.profile.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: active.text,
                                              fontSize: isStory ? 12.5 : 11,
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
                                                fontSize: isStory ? 9.5 : 8.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (lead != null) ...[
                                  SizedBox(height: isStory ? 8 : 6),
                                  AspectRatio(
                                    aspectRatio: isStory ? 16 / 10 : 2.15,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: active.accent
                                              .withValues(alpha: 0.55),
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
                                                stops: [0.0, 0.45, 1.0],
                                                colors: [
                                                  Color(0x38000000),
                                                  Colors.transparent,
                                                  Color(0xEB000000),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 7,
                                            right: 7,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xCC050A14),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: active.accent,
                                                ),
                                              ),
                                              child: const Text(
                                                'Your Top Game',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 8.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 8,
                                            right: 8,
                                            bottom: 7,
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                SizedBox(
                                                  width: isStory ? 34 : 26,
                                                  height: isStory ? 44 : 34,
                                                  child: WrappedPoster(
                                                    title: lead.title,
                                                    coverUrl: lead.coverUrl,
                                                    compact: true,
                                                    showTitle: false,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    lead.title,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize:
                                                          isStory ? 11 : 9.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .schedule_rounded,
                                                          size: isStory
                                                              ? 11
                                                              : 9.5,
                                                          color: active.accent,
                                                        ),
                                                        const SizedBox(width: 2),
                                                        Text(
                                                          '${lead.hours}',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: isStory
                                                                ? 12
                                                                : 10.5,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            fontFeatures: const [
                                                              FontFeature
                                                                  .tabularFigures(),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const Text(
                                                      'Hours',
                                                      style: TextStyle(
                                                        color: Colors.white70,
                                                        fontSize: 8,
                                                        fontWeight:
                                                            FontWeight.w700,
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
                                ],
                                // Stat rows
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
                                      Divider(color: active.border, height: 1),
                                      _statRow(
                                        active,
                                        Icons.emoji_events_rounded,
                                        'Total Trophies',
                                        fmt.format(data.trophies!.total),
                                        isStory,
                                      ),
                                    ],
                                    Divider(color: active.border, height: 1),
                                    _statRow(
                                      active,
                                      Icons.schedule_rounded,
                                      'Hours Played',
                                      fmt.format(data.totals.hours),
                                      isStory,
                                    ),
                                    if (isStory) ...[
                                      Divider(color: active.border, height: 1),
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
                                  Divider(color: active.border, height: 1),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _inlineTier(
                                        active,
                                        fmt,
                                        'platinum',
                                        data.trophies!.platinum,
                                      ),
                                      _inlineTier(
                                        active,
                                        fmt,
                                        'gold',
                                        data.trophies!.gold,
                                      ),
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
                                // Card footer
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${data.year} WRAP-UP',
                                      style: TextStyle(
                                        color: active.text,
                                        fontSize: isStory ? 9.5 : 8.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                    Text(
                                      'SaveState',
                                      style: TextStyle(
                                        color: active.muted,
                                        fontSize: isStory ? 9.5 : 8.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarCircle(
    WrappedShareVariant active,
    double size,
    Color borderColor,
  ) {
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
            fontSize: size * 0.45,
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
        border: Border.all(color: borderColor, width: 1.5),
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
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: active.text,
                fontSize: isStory ? 10.5 : 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: active.text,
              fontSize: isStory ? 13 : 11.5,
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
          size: 18,
          graded: false,
          shrinkWrapWidth: true,
        ),
        const SizedBox(width: 4),
        Text(
          fmt.format(count),
          style: TextStyle(
            color: active.text,
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
