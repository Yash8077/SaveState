import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/wrapped_loader.dart';
import 'wrapped_poster.dart';

/// Stats entry card — controlled strictly by the server's `showOnStats` flag:
/// - Visible & highlighted ONLY from 15 Dec Y through 7 Jan Y+1 (IST).
/// - Completely hidden otherwise (no "not ready" card, never revived by late syncs).
class WrappedStatsTeaser extends StatelessWidget {
  final WrappedEnvelope? envelope;

  const WrappedStatsTeaser({super.key, required this.envelope});

  @override
  Widget build(BuildContext context) {
    final env = envelope;
    if (env == null || !env.showOnStats || env.data == null || env.data!.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final data = env.data!;
    final heading =
        (env.title ?? data.title ?? 'Your ${data.year} Wrapped').toUpperCase();
    final lead = data.topGames.isNotEmpty ? data.topGames.first : null;
    final hoursStr = NumberFormat.decimalPattern().format(data.totals.hours);
    final eyebrow =
        env.status == 'so_far' ? 'STILL COUNTING' : 'UPDATING THROUGH 7 JAN';
    final radius = BorderRadius.circular(24);
    void openWrapped() => context.push('/wrapped?year=${data.year}');

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            if (lead != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Opacity(
                          opacity: 0.30,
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
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              cs.surfaceContainerHigh.withValues(alpha: 0.94),
                              cs.surfaceContainerHigh.withValues(alpha: 0.86),
                              Color.alphaBlend(
                                cs.primary.withValues(alpha: 0.14),
                                cs.surfaceContainerHigh.withValues(alpha: 0.78),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radius,
                onTap: openWrapped,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 12,
                                  color: cs.primary,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    eyebrow,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              heading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.2,
                                height: 1.15,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text.rich(
                              TextSpan(
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${hoursStr}h',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: cs.primary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' · ${data.totals.gamesPlayed} games',
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: openWrapped,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text(
                          'Watch it',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
