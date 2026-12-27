import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'wrapped_palette.dart';
import 'wrapped_tokens.dart';

String formatWrappedArrivalDate(String iso) {
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  return DateFormat('d MMM y').format(parsed);
}

class WrappedNotReadyState extends StatelessWidget {
  final int year;
  final String availableAt;
  final WrappedPalette palette;
  final List<int> availableYears;
  final ValueChanged<int>? onSelectYear;
  final VoidCallback onPreviewFull;
  final VoidCallback onBack;

  const WrappedNotReadyState({
    super.key,
    required this.year,
    required this.availableAt,
    required this.palette,
    this.availableYears = const [],
    this.onSelectYear,
    required this.onPreviewFull,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final arrival = formatWrappedArrivalDate(availableAt);
    return Scaffold(
      backgroundColor: palette.stageBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: palette.panelHigh,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    color: palette.accentA,
                    size: 42,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Your $year Wrapped isn\'t ready yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$year covers 1 Jan to 31 Dec. Come back on $arrival to unwrap the full year.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.textMuted, fontSize: 13.5),
                  ),
                  if (availableYears.isNotEmpty && onSelectYear != null) ...[
                    const SizedBox(height: 18),
                    Text(
                      'PAST YEARS',
                      style: TextStyle(
                        color: palette.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final yr in availableYears)
                          ActionChip(
                            label: Text('$yr'),
                            onPressed: () => onSelectYear!(yr),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (kDebugMode)
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: WrappedMotionTokens.minTapTarget,
                            minHeight: WrappedMotionTokens.minTapTarget,
                          ),
                          child: FilledButton(
                            onPressed: onPreviewFull,
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.accentA,
                              foregroundColor: palette.onAccentA,
                            ),
                            child: const Text('DEV Preview'),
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
                            foregroundColor: palette.text,
                            side: BorderSide(color: palette.border),
                          ),
                          child: const Text('Back to Stats'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WrappedLoadingState extends StatelessWidget {
  final WrappedPalette palette;
  const WrappedLoadingState({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: palette.stageBg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 180,
              height: 28,
              decoration: BoxDecoration(
                color: palette.panelHigh,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 18),
            CircleAvatar(radius: 56, backgroundColor: palette.panelHigh),
            const SizedBox(height: 18),
            Container(
              width: 240,
              height: 52,
              decoration: BoxDecoration(
                color: palette.panel,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WrappedEmptyState extends StatelessWidget {
  final int year;
  final WrappedPalette palette;
  final VoidCallback onPreviewFull;
  final VoidCallback onBack;

  const WrappedEmptyState({
    super.key,
    required this.year,
    required this.palette,
    required this.onPreviewFull,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: palette.stageBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: palette.panelHigh,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, color: palette.accentA, size: 42),
                  const SizedBox(height: 14),
                  Text(
                    'Not enough play data for $year yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Log sessions or sync your PlayStation history, and your $year Wrap-Up will build automatically.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.textMuted, fontSize: 13.5),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (kDebugMode)
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: WrappedMotionTokens.minTapTarget,
                            minHeight: WrappedMotionTokens.minTapTarget,
                          ),
                          child: FilledButton(
                            onPressed: onPreviewFull,
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.accentA,
                              foregroundColor: palette.onAccentA,
                            ),
                            child: const Text('Preview 2026 Fixture'),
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
                            foregroundColor: palette.text,
                            side: BorderSide(color: palette.border),
                          ),
                          child: const Text('Back to Stats'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WrappedErrorState extends StatelessWidget {
  final String message;
  final WrappedPalette palette;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const WrappedErrorState({
    super.key,
    required this.message,
    required this.palette,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: palette.stageBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: palette.panelHigh,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded,
                      color: palette.accentC, size: 42),
                  const SizedBox(height: 14),
                  Text(
                    'Could not load your Wrap-Up',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.textMuted, fontSize: 13.5),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: WrappedMotionTokens.minTapTarget,
                          minHeight: WrappedMotionTokens.minTapTarget,
                        ),
                        child: FilledButton.icon(
                          onPressed: onRetry,
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.accentA,
                            foregroundColor: palette.onAccentA,
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Retry'),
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
                            foregroundColor: palette.text,
                            side: BorderSide(color: palette.border),
                          ),
                          child: const Text('Back to Stats'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
