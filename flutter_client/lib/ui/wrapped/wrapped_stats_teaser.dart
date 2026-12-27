import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/wrapped_loader.dart';
import 'wrapped_poster.dart';
import 'wrapped_states.dart';
import 'wrapped_tokens.dart';

/// Always-visible Wrapped entry point on Stats:
/// - Highlights 1-15 Jan (while late sessions recalculate).
/// - Keeps older completed years viewable via year chips.
/// - Shows a friendly "not ready yet" card with arrival date when no year is complete.
class WrappedStatsTeaser extends StatelessWidget {
  final WrappedEnvelope? envelope;

  const WrappedStatsTeaser({super.key, required this.envelope});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final env = envelope;
    final fallbackYear = DateTime.now().year;
    final nextYear = env?.nextYear ?? fallbackYear;
    final nextAvailableAt = env?.nextAvailableAt ?? '${nextYear + 1}-01-01';
    final ready = env?.status == 'ready' && env?.data != null && !env!.data!.isEmpty;
    final olderYears = (env?.availableYears ?? const <WrappedYearSummary>[])
        .where((y) => !ready || y.year != env!.year)
        .toList();

    if (!ready || env?.data == null) {
      final arrival = formatWrappedArrivalDate(nextAvailableAt);
      return Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: cs.outlineVariant),
        ),
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 560;
            final info = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_available_rounded, size: 14, color: cs.primary),
                      const SizedBox(width: 5),
                      Text(
                        'WRAPPED',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your $nextYear Wrapped arrives $arrival',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Each year covers 1 Jan to 31 Dec and unlocks on 1 Jan of the new year.',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
                if (olderYears.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final y in olderYears)
                        ActionChip(
                          label: Text('${y.year} · ${y.hours}h'),
                          onPressed: () => context.push('/wrapped?year=${y.year}'),
                        ),
                    ],
                  ),
                ],
              ],
            );
            final btn = ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: WrappedMotionTokens.minTapTarget,
                minHeight: WrappedMotionTokens.minTapTarget,
              ),
              child: OutlinedButton(
                onPressed: () => context.push('/wrapped'),
                child: const Text('Open Wrapped'),
              ),
            );
            if (wide) {
              return Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 16),
                  btn,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                info,
                const SizedBox(height: 14),
                btn,
              ],
            );
          },
        ),
      );
    }

    final data = env!.data!;
    final highlighted = env.highlightYear != null && env.year == env.highlightYear;
    final topThree = data.topGames.take(3).toList();
    final lead = topThree.isNotEmpty ? topThree.first : null;
    final hoursStr = NumberFormat.decimalPattern().format(data.totals.hours);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: highlighted ? cs.primary : cs.outlineVariant,
            width: highlighted ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            if (lead != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: Opacity(
                          opacity: 0.36,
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
                              cs.surfaceContainerHigh.withValues(alpha: 0.96),
                              cs.surfaceContainerHigh.withValues(alpha: 0.88),
                              cs.surfaceContainerHigh.withValues(alpha: 0.72),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 560;
                  final info = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (highlighted) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 12,
                                color: cs.onPrimary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'NEW · LIVE THROUGH 15 JAN',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: cs.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text.rich(
                        TextSpan(
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: cs.onSurface,
                          ),
                          children: [
                            TextSpan(text: 'YOUR ${data.year} WRAP-UP'),
                            TextSpan(
                              text: '_',
                              style: TextStyle(color: cs.primary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                          children: [
                            TextSpan(
                              text: hoursStr,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: cs.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' hours across ${data.totals.gamesPlayed} games',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: WrappedMotionTokens.minTapTarget,
                              minHeight: WrappedMotionTokens.minTapTarget,
                            ),
                            child: FilledButton.icon(
                              onPressed: () =>
                                  context.push('/wrapped?year=${data.year}'),
                              icon: const Icon(Icons.play_arrow_rounded, size: 20),
                              label: const Text('Watch it'),
                            ),
                          ),
                          for (final y in olderYears)
                            ActionChip(
                              label: Text('${y.year}'),
                              onPressed: () =>
                                  context.push('/wrapped?year=${y.year}'),
                            ),
                        ],
                      ),
                    ],
                  );

                  final thumbs = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < topThree.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Container(
                          width: wide ? 80 : 68,
                          height: wide ? 108 : 92,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: i == 0 ? cs.primary : cs.outlineVariant,
                              width: i == 0 ? 1.8 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: WrappedPoster(
                            title: topThree[i].title,
                            coverUrl: topThree[i].coverUrl,
                            compact: true,
                            showTitle: false,
                          ),
                        ),
                      ],
                    ],
                  );

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: info),
                        const SizedBox(width: 16),
                        thumbs,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      info,
                      if (topThree.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        thumbs,
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
