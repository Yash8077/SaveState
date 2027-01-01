import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'floating_scroll_header.dart';
import 'm3_progress.dart';

bool expressiveAnimationsDisabled(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Tactile press-down scale wrapper with optional subtle haptic click.
class ExpressivePressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const ExpressivePressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.haptic = false,
  });

  @override
  State<ExpressivePressable> createState() => _ExpressivePressableState();
}

class _ExpressivePressableState extends State<ExpressivePressable> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (_pressed == next || !mounted) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = expressiveAnimationsDisabled(context);
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: enabled
          ? (_) {
              _setPressed(true);
              if (widget.haptic) HapticFeedback.selectionClick();
            }
          : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: disabled || !_pressed ? 1.0 : widget.pressedScale,
        duration: Duration(milliseconds: _pressed ? 110 : 220),
        curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Material 3 Expressive action/toggle button.
///
/// Follows M3 Expressive shape language:
/// - **Unselected / inactive** (`selected == false`): outlined **pill**
///   (transparent fill, hairline outline, full pill radius).
/// - **Enabled / selected** (`selected == true`): filled **rounded square**
///   (`selectedRadius = 14`, morphing tighter on press).
/// - Swaps its icon for [M3Loading] while [busy] is true.
class ExpressiveMorphButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final bool selected;
  final bool busy;
  final double height;
  final double restRadius;
  final double pressedRadius;
  final double selectedRadius;
  final double selectedPressedRadius;

  const ExpressiveMorphButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.selected = false,
    this.busy = false,
    this.height = 50,
    this.restRadius = 25,
    this.pressedRadius = 12,
    this.selectedRadius = 14,
    this.selectedPressedRadius = 10,
  });

  @override
  State<ExpressiveMorphButton> createState() => _ExpressiveMorphButtonState();
}

class _ExpressiveMorphButtonState extends State<ExpressiveMorphButton> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (_pressed == next || !mounted) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disabled = expressiveAnimationsDisabled(context);
    final active = widget.onTap != null && !widget.busy;
    final interactiveOrBusy = active || widget.busy;
    final isSelected = widget.selected;
    final isMorphed = !disabled && (_pressed || widget.busy);

    final targetRadius = isSelected
        ? (isMorphed ? widget.selectedPressedRadius : widget.selectedRadius)
        : (isMorphed ? widget.pressedRadius : widget.restRadius);
    final radius = BorderRadius.circular(targetRadius);

    // Selected/enabled = filled rounded square; unselected/disabled = outline pill.
    final Color bg;
    final Color fg;
    final Color borderColor;
    final double borderWidth;

    if (isSelected) {
      final filledBg = widget.primary ? cs.primary : cs.secondaryContainer;
      final filledFg = widget.primary ? cs.onPrimary : cs.onSecondaryContainer;
      bg = interactiveOrBusy ? filledBg : filledBg.withValues(alpha: 0.45);
      fg = interactiveOrBusy ? filledFg : filledFg.withValues(alpha: 0.6);
      borderColor = widget.primary
          ? cs.primary.withValues(alpha: 0.45)
          : cs.outlineVariant.withValues(alpha: 0.55);
      borderWidth = 1.0;
    } else {
      final baseAccent = widget.primary ? cs.primary : cs.onSurface;
      final baseOutline = widget.primary ? cs.primary : cs.outline;
      bg = Colors.transparent;
      fg = interactiveOrBusy ? baseAccent : baseAccent.withValues(alpha: 0.42);
      borderColor = interactiveOrBusy
          ? baseOutline.withValues(alpha: widget.primary ? 0.85 : 0.72)
          : baseOutline.withValues(alpha: 0.34);
      borderWidth = 1.4;
    }

    return GestureDetector(
      onTapDown: active
          ? (_) {
              _setPressed(true);
              HapticFeedback.selectionClick();
            }
          : null,
      onTapUp: active ? (_) => _setPressed(false) : null,
      onTapCancel: active ? () => _setPressed(false) : null,
      onTap: active ? widget.onTap : null,
      child: AnimatedScale(
        scale: disabled || !_pressed ? 1.0 : 0.96,
        duration: Duration(milliseconds: _pressed ? 100 : 210),
        curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: AnimatedContainer(
          duration: disabled
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          height: widget.height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: disabled
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: anim,
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: widget.busy
                    ? SizedBox(
                        key: const ValueKey('busy'),
                        width: 20,
                        height: 20,
                        child: M3Loading(size: 20, color: fg),
                      )
                    : Icon(
                        widget.icon,
                        key: ValueKey(widget.icon.codePoint),
                        size: 19,
                        color: fg,
                      ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: AnimatedSwitcher(
                  duration: disabled
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: Text(
                    widget.label,
                    key: ValueKey(widget.label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared curved rect tween for seamless cover-art Hero zooms.
RectTween coverHeroRectTween(Rect? begin, Rect? end) =>
    MaterialRectCenterArcTween(begin: begin, end: end);

/// Builds a Hero flight shuttle that keeps the already-decoded source artwork
/// crisp, smoothly interpolates its corner radius between [cardRadius] and
/// [detailsRadius] on both push and pop, and clips beneath any enclosing
/// [FloatingScrollHeader] sticky title bar so scrolled-under cards never paint
/// over the header during the flight.
HeroFlightShuttleBuilder coverHeroFlightShuttle({
  required BorderRadius cardRadius,
  required BorderRadius detailsRadius,
}) {
  Rect? globalRectOf(BuildContext ctx) {
    final ro = ctx.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return null;
    return ro.localToGlobal(Offset.zero) & ro.size;
  }

  return (
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final sourceHero = fromHeroContext.widget as Hero;
    final shuttleChild = sourceHero.child;
    final cardContext = flightDirection == HeroFlightDirection.push
        ? fromHeroContext
        : toHeroContext;
    final detailsContext = flightDirection == HeroFlightDirection.push
        ? toHeroContext
        : fromHeroContext;

    final bodyRect = FloatingHeaderBounds.bodyRectOf(cardContext);
    final cardRect = globalRectOf(cardContext);
    final detailsRect = globalRectOf(detailsContext);
    final tuckedUnderHeader = bodyRect != null &&
        cardRect != null &&
        cardRect.top < bodyRect.top;
    final hiddenUnderHeader = bodyRect != null &&
        cardRect != null &&
        cardRect.bottom <= bodyRect.top + 4;
    final rectTween = (tuckedUnderHeader && detailsRect != null)
        ? coverHeroRectTween(cardRect, detailsRect)
        : null;

    return AnimatedBuilder(
      animation: animation,
      child: shuttleChild,
      builder: (_, child) {
        final rawT = animation.value;
        final t = Curves.easeOutCubic.transform(rawT);
        final radius = BorderRadius.lerp(cardRadius, detailsRadius, t)!;
        Widget current = ClipRRect(
          borderRadius: radius,
          child: child,
        );

        if (hiddenUnderHeader) {
          current = Opacity(
            opacity: rawT.clamp(0.0, 1.0),
            child: current,
          );
        } else if (tuckedUnderHeader &&
            bodyRect != null &&
            detailsRect != null &&
            rectTween != null) {
          final flightRect = rectTween.lerp(rawT);
          if (flightRect != null) {
            // Keep the shuttle strictly under bodyRect.top near the card; if
            // the destination poster sits higher than a tall header (e.g.
            // Discover + SearchBar), release the clip only as it nears details.
            const releaseStart = 0.65;
            final detailsTop = detailsRect.top;
            final headerBottom = bodyRect.top;
            final clipWorldTop = (detailsTop < headerBottom && rawT > releaseStart)
                ? headerBottom +
                    (detailsTop - headerBottom) *
                        ((rawT - releaseStart) / (1.0 - releaseStart))
                : headerBottom;
            final localTop =
                (clipWorldTop - flightRect.top).clamp(0.0, flightRect.height);
            if (localTop > 0.0) {
              current = ClipRect(
                clipper: _HeroTopClipper(localTop),
                child: current,
              );
            }
          }
        }

        return Material(
          type: MaterialType.transparency,
          child: current,
        );
      },
    );
  };
}

class _HeroTopClipper extends CustomClipper<Rect> {
  final double top;

  const _HeroTopClipper(this.top);

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, top, size.width, size.height);

  @override
  bool shouldReclip(covariant _HeroTopClipper oldClipper) =>
      oldClipper.top != top;
}

/// Smooth rolling counter for numeric stats (hours, sessions, days, scores).
class ExpressiveCountUp extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;

  const ExpressiveCountUp({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 650),
  });

  @override
  Widget build(BuildContext context) {
    final disabled = expressiveAnimationsDisabled(context);
    final tabularStyle = (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (disabled || value <= 0) {
      return Text('$prefix$value$suffix', style: tabularStyle);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(
        '$prefix${v.round()}$suffix',
        style: tabularStyle,
      ),
    );
  }
}

/// Pulsing artwork placeholder with a faint controller watermark silhouette.
class ExpressiveImagePlaceholder extends StatefulWidget {
  final Color? color;
  final double iconSize;

  const ExpressiveImagePlaceholder({
    super.key,
    this.color,
    this.iconSize = 30,
  });

  @override
  State<ExpressiveImagePlaceholder> createState() =>
      _ExpressiveImagePlaceholderState();
}

class _ExpressiveImagePlaceholderState extends State<ExpressiveImagePlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (expressiveAnimationsDisabled(context)) {
      if (_pulse.isAnimating) _pulse.stop();
    } else {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disabled = expressiveAnimationsDisabled(context);
    final base = widget.color ?? cs.surfaceContainerHighest;
    if (disabled) {
      return ColoredBox(
        color: base,
        child: Center(
          child: Icon(
            Icons.videogame_asset_rounded,
            size: widget.iconSize,
            color: cs.onSurfaceVariant.withValues(alpha: 0.22),
          ),
        ),
      );
    }
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) {
        final t = Curves.easeInOut.transform(_pulse.value);
        return ColoredBox(
          color: Color.lerp(base, cs.primary.withValues(alpha: 0.14), t * 0.45)!,
          child: Center(
            child: Icon(
              Icons.videogame_asset_rounded,
              size: widget.iconSize,
              color: cs.onSurfaceVariant.withValues(alpha: 0.14 + 0.12 * t),
            ),
          ),
        );
      },
    );
  }
}
