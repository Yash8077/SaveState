import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/wrapped_demo.dart';
import '../widgets/trophy_tier.dart';
import 'wrapped_motion.dart';
import 'wrapped_palette.dart';
import 'wrapped_poster.dart';
import 'wrapped_tokens.dart';

class WrappedScanlineWipe extends StatefulWidget {
  final int wipeTrigger;
  final int glitchPattern;
  final WrappedPalette palette;
  final bool onHero;

  const WrappedScanlineWipe({
    super.key,
    required this.wipeTrigger,
    required this.glitchPattern,
    required this.palette,
    required this.onHero,
  });

  @override
  State<WrappedScanlineWipe> createState() => _WrappedScanlineWipeState();
}

class _WrappedScanlineWipeState extends State<WrappedScanlineWipe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: WrappedMotionTokens.wipe,
    );
  }

  @override
  void didUpdateWidget(covariant WrappedScanlineWipe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.wipeTrigger != oldWidget.wipeTrigger && widget.wipeTrigger > 0) {
      if (!wrappedAnimationsDisabled(context)) {
        _ctrl.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (wrappedAnimationsDisabled(context)) return const SizedBox.shrink();

    final a = widget.onHero ? widget.palette.heroAccentA : widget.palette.accentA;
    final b = widget.onHero ? widget.palette.heroAccentB : widget.palette.accentB;
    final c = widget.onHero ? widget.palette.heroAccentC : widget.palette.accentC;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          if (!_ctrl.isAnimating) return const SizedBox.shrink();
          return CustomPaint(
            size: Size.infinite,
            painter: _WipePainter(
              progress: _ctrl.value,
              pattern: widget.glitchPattern,
              a: a,
              b: b,
              c: c,
            ),
          );
        },
      ),
    );
  }
}

class _WipePainter extends CustomPainter {
  final double progress;
  final int pattern;
  final Color a;
  final Color b;
  final Color c;

  const _WipePainter({
    required this.progress,
    required this.pattern,
    required this.a,
    required this.b,
    required this.c,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final eased = WrappedMotionTokens.easeOutCubic.transform(progress);
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final split = WrappedMotionTokens.wipeRgbSplitPx;

    final bands = pattern == 1
        ? const [(0.14, 0.12, -1), (0.42, 0.18, 1), (0.74, 0.10, -1)]
        : pattern == 2
            ? const [(0.22, 0.16, 1), (0.54, 0.14, -1), (0.82, 0.08, 1)]
            : const [(0.10, 0.15, 1), (0.48, 0.12, -1), (0.68, 0.14, 1)];

    for (final (topFrac, hFrac, dir) in bands) {
      final dx = dir * size.width * (0.35 - 1.4 * eased);
      final top = size.height * topFrac;
      final height = size.height * hFrac;

      canvas.drawRect(
        Rect.fromLTWH(dx - split, top, size.width, height),
        Paint()..color = a.withValues(alpha: 0.72 * opacity),
      );
      canvas.drawRect(
        Rect.fromLTWH(dx, top, size.width, height),
        Paint()..color = b.withValues(alpha: 0.75 * opacity),
      );
      canvas.drawRect(
        Rect.fromLTWH(dx + split, top, size.width, height),
        Paint()..color = c.withValues(alpha: 0.72 * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WipePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pattern != pattern;
}

class WrappedHeroStack extends StatefulWidget {
  final List<WrappedTopGame> games;
  final bool trophiesAvailable;
  final WrappedPalette palette;
  final bool active;
  final Color? accentColor;

  const WrappedHeroStack({
    super.key,
    required this.games,
    required this.trophiesAvailable,
    required this.palette,
    required this.active,
    this.accentColor,
  });

  @override
  State<WrappedHeroStack> createState() => _WrappedHeroStackState();
}

class _WrappedHeroStackState extends State<WrappedHeroStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: WrappedMotionTokens.introFloat,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.games.isEmpty) return const SizedBox.shrink();
    final disabled = wrappedAnimationsDisabled(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final desktop = screenW >= 900;
    final boxW = desktop ? 460.0 : math.min(screenW * 0.88, 420.0);
    final boxH = desktop ? 390.0 : 264.0;
    final leadW = desktop ? 240.0 : 168.0;
    final leadH = desktop ? 320.0 : 224.0;
    final sideW = desktop ? 208.0 : 144.0;
    final sideH = desktop ? 288.0 : 192.0;
    final accent = widget.accentColor ?? widget.palette.heroAccentA;
    final lead = widget.games[0];
    final second = widget.games.length > 1 ? widget.games[1] : lead;
    final third = widget.games.length > 2 ? widget.games[2] : second;

    Widget stack = SizedBox(
      width: boxW,
      height: boxH,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: desktop ? 0 : 8,
            top: desktop ? 26 : 18,
            child: Transform.rotate(
              angle: -0.15,
              child: _posterFrame(
                  third, sideW, sideH, widget.palette.heroBorder),
            ),
          ),
          Positioned(
            right: desktop ? 0 : 8,
            top: desktop ? 26 : 18,
            child: Transform.rotate(
              angle: 0.14,
              child: _posterFrame(
                  second, sideW, sideH, widget.palette.heroBorder),
            ),
          ),
          _posterFrame(lead, leadW, leadH, accent, width: 2),
          if (widget.trophiesAvailable) ...[
            Positioned(
              left: desktop ? 64 : 44,
              bottom: 0,
              child: _trophyChip('platinum', desktop ? 36 : 28),
            ),
            Positioned(
              right: desktop ? 64 : 44,
              bottom: 0,
              child: _trophyChip('gold', desktop ? 36 : 28),
            ),
          ],
        ],
      ),
    );

    if (disabled || !widget.active) return stack;

    return AnimatedBuilder(
      animation: _floatCtrl,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -8 * _floatCtrl.value),
        child: child,
      ),
      child: stack,
    );
  }

  Widget _posterFrame(
    WrappedTopGame game,
    double w,
    double h,
    Color border, {
    double width = 1.4,
  }) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: width),
      ),
      clipBehavior: Clip.antiAlias,
      child: WrappedPoster(
        title: game.title,
        coverUrl: game.coverUrl,
        showTitle: false,
      ),
    );
  }

  Widget _trophyChip(String tier, double size) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: widget.palette.heroBg,
        shape: BoxShape.circle,
        border: Border.all(color: widget.palette.heroBorder),
      ),
      child: TrophyTierIcon(
        type: tier,
        size: size,
        graded: false,
        shrinkWrapWidth: true,
      ),
    );
  }
}
