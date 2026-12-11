import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../models/wrapped_demo.dart';
import '../../widgets/save_state_mark.dart';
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

  const CoverSlide({
    super.key,
    required this.data,
    required this.palette,
    required this.active,
    required this.showHint,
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
    final posters = widget.data.topGames.take(4).toList();
    final tiltRad = (WrappedMotionTokens.introTiltDeg * math.pi) / 180;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (posters.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _collageTile(posters[0], -tiltRad, -28, disabled),
                if (posters.length > 1)
                  _collageTile(posters[1], tiltRad, 28, disabled)
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
        WrappedReveal(
          active: widget.active,
          index: 0,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.palette.heroBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: widget.palette.heroBorder),
                ),
                child: const SaveStateMark(size: 30),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.palette.heroBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: widget.palette.heroAccentA),
                ),
                child: Text(
                  widget.data.yearTheme.word,
                  style: TextStyle(
                    color: widget.palette.heroAccentA,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${widget.data.year} WRAP-UP_',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: widget.palette.heroText,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        WrappedReveal(
          active: widget.active,
          index: 1,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.palette.heroAccentA,
                width: 3,
              ),
            ),
            child: UserAvatar(
              image: widget.data.profile.avatarAsset,
              name: widget.data.profile.name,
              size: 112,
            ),
          ),
        ),
        const SizedBox(height: 16),
        WrappedReveal(
          active: widget.active,
          index: 2,
          child: Column(
            children: [
              Text(
                widget.data.profile.name,
                style: TextStyle(
                  color: widget.palette.heroText,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  if (widget.data.profile.joinedYear != null)
                    Text(
                      'Joined ${widget.data.profile.joinedYear}',
                      style: TextStyle(
                        color: widget.palette.heroMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (widget.data.hasTrophies && widget.data.trophies != null)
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
                            fontSize: 13,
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
        if (widget.showHint) ...[
          const SizedBox(height: 26),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                color: widget.palette.heroAccentA,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _collageTile(
    WrappedTopGame game,
    double angle,
    double startDx,
    bool disabled,
  ) {
    final card = Container(
      width: 78,
      height: 106,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: widget.palette.heroBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: WrappedPoster(
        title: game.title,
        coverUrl: game.coverUrl,
        compact: true,
      ),
    );

    if (disabled) {
      return Transform.rotate(angle: angle, child: card);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: widget.active ? 1 : 0),
      duration: const Duration(milliseconds: 700),
      curve: WrappedMotionTokens.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: (0.9 * t).clamp(0.0, 1.0),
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
