import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../widgets/user_avatar.dart';
import '../wrapped_motion.dart';
import '../wrapped_palette.dart';
import '../wrapped_poster.dart';
import '../wrapped_tokens.dart';

class CoverSlide extends StatefulWidget {
  final WrappedData data;
  final WrappedPalette palette;
  final bool active;
  final bool showHint;
  final Color? accentColor;
  final String resetToken;

  const CoverSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.showHint,
    this.accentColor,
    this.resetToken = '',
  });

  @override
  State<CoverSlide> createState() => _CoverSlideState();
}

class _CoverSlideState extends State<CoverSlide>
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

  bool get _preferTouchHint =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final desktop = screenW >= 900;
    final accent = widget.accentColor ?? widget.palette.heroAccentA;
    final posters = widget.data.topGames.take(3).toList();
    final tiltRad = (WrappedMotionTokens.introTiltDeg * math.pi) / 180;

    final hintChip = widget.showHint
        ? Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: widget.palette.heroBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: widget.palette.heroBorder),
            ),
            alignment: Alignment.center,
            child: Text(
              _preferTouchHint
                  ? 'Swipe up to start'
                  : 'Scroll or press the down key',
              style: TextStyle(
                color: accent,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          )
        : null;

    final identityBlock = Column(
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
            padding: EdgeInsets.symmetric(
              horizontal: desktop ? 16 : 14,
              vertical: desktop ? 12 : 10,
            ),
            decoration: BoxDecoration(
              color: widget.palette.heroBg.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.22),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Image.asset(
              'assets/wrapped/ps-logo.png',
              width: desktop ? 46 : 36,
              height: desktop ? 36 : 28,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              semanticLabel: 'PlayStation',
            ),
          ),
        ),
        SizedBox(height: desktop ? 14 : 12),
        Text(
          '${widget.data.year} WRAP-UP',
          textAlign: desktop ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            color: widget.palette.heroText,
            fontSize: desktop ? 52 : 36,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            height: 1.05,
          ),
        ),
        SizedBox(height: desktop ? 22 : 16),
        WrappedReveal(
          active: widget.active,
          resetToken: widget.resetToken,
          index: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 3),
                ),
                child: UserAvatar(
                  image: widget.data.profile.avatarAsset,
                  name: widget.data.profile.name,
                  size: desktop ? 84 : 68,
                ),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.data.profile.name,
                      style: TextStyle(
                        color: widget.palette.heroText,
                        fontSize: desktop ? 26 : 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (widget.data.profile.joinedYear != null)
                          Text(
                            'Joined ${widget.data.profile.joinedYear}',
                            style: TextStyle(
                              color: widget.palette.heroMuted,
                              fontSize: desktop ? 15 : 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (widget.data.hasTrophies &&
                            widget.data.trophies?.level != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: WrappedTrophyTierColors.gold,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Level ${widget.data.trophies!.level}',
                                style: TextStyle(
                                  color: widget.palette.heroMuted,
                                  fontSize: desktop ? 15 : 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (desktop && hintChip != null) ...[
          const SizedBox(height: 24),
          hintChip,
        ],
      ],
    );

    final collageBlock = posters.isEmpty
        ? const SizedBox.shrink()
        : SizedBox(
            width: desktop ? 460 : math.min(screenW * 0.88, 420),
            height: desktop ? 360 : 210,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: desktop ? 10 : 8,
                  top: desktop ? 24 : 16,
                  child: _collageTile(
                    posters[0],
                    -tiltRad,
                    -22,
                    disabled,
                    desktop ? 196 : 122,
                    desktop ? 260 : 162,
                    Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                if (posters.length > 1)
                  Positioned(
                    right: desktop ? 10 : 8,
                    top: desktop ? 24 : 16,
                    child: _collageTile(
                      posters[1],
                      tiltRad,
                      22,
                      disabled,
                      desktop ? 196 : 122,
                      desktop ? 260 : 162,
                      Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                if (posters.isNotEmpty)
                  _collageTile(
                    posters.length > 2 ? posters[2] : posters[0],
                    0,
                    0,
                    disabled,
                    desktop ? 220 : 138,
                    desktop ? 292 : 184,
                    Colors.white.withValues(alpha: 0.26),
                    borderW: 1.4,
                  ),
              ],
            ),
          );

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: identityBlock),
          const SizedBox(width: 48),
          collageBlock,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        identityBlock,
        if (posters.isNotEmpty) ...[
          const SizedBox(height: 20),
          collageBlock,
        ],
        if (hintChip != null) ...[
          const SizedBox(height: 18),
          hintChip,
        ],
      ],
    );
  }

  Widget _collageTile(
    WrappedTopGame game,
    double angle,
    double startDx,
    bool disabled,
    double width,
    double height,
    Color border, {
    double borderW = 1.4,
  }) {
    final card = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: borderW),
      ),
      clipBehavior: Clip.antiAlias,
      child: WrappedPoster(
        title: game.title,
        coverUrl: game.coverUrl,
        compact: true,
        showTitle: false,
      ),
    );

    if (disabled) {
      return Transform.rotate(angle: angle, child: card);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.72, end: widget.active ? 1.0 : 0.88),
      duration: const Duration(milliseconds: 650),
      curve: WrappedMotionTokens.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: (0.94 * t).clamp(0.6, 1.0),
        child: Transform.translate(
          offset: Offset(startDx * (1 - t), 0),
          child: Transform.rotate(angle: angle, child: child),
        ),
      ),
      child: AnimatedBuilder(
        animation: _floatCtrl,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, -6 * _floatCtrl.value),
          child: child,
        ),
        child: card,
      ),
    );
  }
}
