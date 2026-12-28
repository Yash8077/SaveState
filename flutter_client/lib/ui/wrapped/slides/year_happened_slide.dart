import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_tokens.dart';

class YearHappenedSlide extends StatefulWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final String resetToken;
  final Color? accentColor;

  const YearHappenedSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.resetToken,
    this.accentColor,
  });

  @override
  State<YearHappenedSlide> createState() => _YearHappenedSlideState();
}

class _YearHappenedSlideState extends State<YearHappenedSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: WrappedMotionTokens.introFloat,
    )..repeat();
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final desktop = size.width >= 900;
    final accent = widget.accentColor ?? widget.palette.heroAccentB;
    final disabled = wrappedAnimationsDisabled(context);
    final ps5Height = desktop
        ? math.min(size.height * 0.52, 420.0)
        : size.height * 0.40;
    final avgPerDay = widget.data.totals.avgHoursPerActiveDay != null
        ? widget.data.totals.avgHoursPerActiveDay!.toStringAsFixed(1)
        : widget.data.rhythm.daysPlayed > 0
            ? (widget.data.totals.hours / widget.data.rhythm.daysPlayed)
                .toStringAsFixed(1)
            : '0';

    final statColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        WrappedReveal(
          active: widget.active,
          resetToken: widget.resetToken,
          index: 0,
          fadeOnly: true,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: widget.palette.heroBg.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: Text(
              'PLAYSTATION 5',
              style: TextStyle(
                color: accent,
                fontSize: desktop ? 12 : 10.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
              ),
            ),
          ),
        ),
        WrappedTypeHeading(
          text: 'WHERE YOUR ${widget.data.year} HAPPENED',
          active: widget.active,
          resetToken: widget.resetToken,
          palette: widget.palette,
          onHero: true,
          accentColor: accent,
          textAlign: desktop ? TextAlign.left : TextAlign.center,
        ),
        const SizedBox(height: 14),
        WrappedReveal(
          active: widget.active,
          resetToken: widget.resetToken,
          index: 0,
          fadeOnly: true,
          child: Column(
            crossAxisAlignment:
                desktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Text(
                'Across ${widget.data.totals.gamesPlayed} games and ${widget.data.rhythm.daysPlayed} active days, you logged',
                textAlign: desktop ? TextAlign.left : TextAlign.center,
                style: TextStyle(
                  color: widget.palette.heroMuted,
                  fontSize: desktop ? 18 : 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              CountUpText(
                value: widget.data.totals.hours,
                active: widget.active,
                resetToken: widget.resetToken,
                style: TextStyle(
                  color: accent,
                  fontSize: desktop ? (size.width < 1100 ? 112 : 136) : 104,
                  fontWeight: FontWeight.w900,
                  height: 0.94,
                ),
              ),
              Text(
                'hours of play ($avgPerDay h/day)',
                style: TextStyle(
                  color: widget.palette.heroText,
                  fontSize: desktop ? 24 : 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final consoleHero = Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: ps5Height * 0.95,
          height: ps5Height * 0.95,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: 0.34),
                accent.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
        // Grounded soft contact shadow so the hardware feels seated on stage
        Positioned(
          bottom: 4,
          child: Container(
            width: ps5Height * 0.78,
            height: 22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: RadialGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _floatCtrl,
          builder: (_, child) {
            final dy = disabled
                ? 0.0
                : -8.0 * math.sin(_floatCtrl.value * math.pi * 2);
            return Transform.translate(offset: Offset(0, dy), child: child);
          },
          child: Image.asset(
            'assets/wrapped/ps5-slim-dualsense.webp',
            height: ps5Height,
            fit: BoxFit.contain,
            semanticLabel: 'PlayStation 5 console and DualSense controller',
          ),
        ),
      ],
    );

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: Center(child: consoleHero)),
          const SizedBox(width: 48),
          Expanded(child: statColumn),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        consoleHero,
        const SizedBox(height: 16),
        statColumn,
      ],
    );
  }
}
