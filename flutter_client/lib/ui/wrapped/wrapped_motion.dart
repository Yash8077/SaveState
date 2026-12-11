import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'wrapped_palette.dart';
import 'wrapped_tokens.dart';

export 'wrapped_charts.dart';

bool wrappedAnimationsDisabled(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

class CountUpText extends StatefulWidget {
  final int value;
  final bool active;
  final String resetToken;
  final TextStyle style;
  final String prefix;
  final String suffix;
  final bool formatNumber;

  const CountUpText({
    super.key,
    required this.value,
    required this.active,
    required this.resetToken,
    required this.style,
    this.prefix = '',
    this.suffix = '',
    this.formatNumber = true,
  });

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasCompletedOnce = false;
  final _fmt = NumberFormat.decimalPattern();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: WrappedMotionTokens.countUp,
    );
    if (widget.active) _triggerIfFirst();
  }

  void _triggerIfFirst() {
    if (_hasCompletedOnce) return;
    _hasCompletedOnce = true;
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant CountUpText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken ||
        oldWidget.value != widget.value) {
      _hasCompletedOnce = false;
      _controller.reset();
    }
    if (widget.active && !_hasCompletedOnce) {
      _triggerIfFirst();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _format(int n) =>
      '${widget.prefix}${widget.formatNumber ? _fmt.format(n) : '$n'}${widget.suffix}';

  @override
  Widget build(BuildContext context) {
    if (wrappedAnimationsDisabled(context) ||
        (_hasCompletedOnce && !_controller.isAnimating)) {
      return Text(
        _format(widget.value),
        style: widget.style.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = WrappedMotionTokens.easeOutCubic.transform(_controller.value);
        final current =
            _hasCompletedOnce ? (widget.value * t).round() : 0;
        return Text(
          _format(current),
          style: widget.style.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
      },
    );
  }
}

class WrappedTypeHeading extends StatefulWidget {
  final String text;
  final bool active;
  final WrappedPalette palette;
  final bool onHero;
  final TextAlign textAlign;

  const WrappedTypeHeading({
    super.key,
    required this.text,
    required this.active,
    required this.palette,
    this.onHero = false,
    this.textAlign = TextAlign.center,
  });

  @override
  State<WrappedTypeHeading> createState() => _WrappedTypeHeadingState();
}

class _WrappedTypeHeadingState extends State<WrappedTypeHeading>
    with SingleTickerProviderStateMixin {
  Timer? _typeTimer;
  late final AnimationController _cursorCtrl;
  int _chars = 0;

  String get _cleanText => widget.text.endsWith('_')
      ? widget.text.substring(0, widget.text.length - 1)
      : widget.text;

  @override
  void initState() {
    super.initState();
    _cursorCtrl = AnimationController(
      vsync: this,
      duration: WrappedMotionTokens.cursorBlink,
    )..repeat();
    if (widget.active) _startTyping();
  }

  void _startTyping() {
    _typeTimer?.cancel();
    setState(() => _chars = 0);
    _typeTimer = Timer.periodic(
      const Duration(milliseconds: WrappedMotionTokens.headingCharMs),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_chars >= _cleanText.length) {
          timer.cancel();
          return;
        }
        setState(() => _chars++);
      },
    );
  }

  @override
  void didUpdateWidget(covariant WrappedTypeHeading oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && (!oldWidget.active || oldWidget.text != widget.text)) {
      _startTyping();
    }
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _cursorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final shown =
        disabled ? _cleanText : _cleanText.substring(0, _chars.clamp(0, _cleanText.length));
    final textColor = widget.onHero ? widget.palette.heroText : widget.palette.text;
    final cursorColor =
        widget.onHero ? widget.palette.heroAccentA : widget.palette.accentA;

    return Text.rich(
      TextSpan(
        style: TextStyle(
          color: textColor,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
        ),
        children: [
          TextSpan(text: shown),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: disabled
                ? Text(
                    '_',
                    style: TextStyle(
                      color: cursorColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                : AnimatedBuilder(
                    animation: _cursorCtrl,
                    builder: (_, __) => Opacity(
                      opacity: _cursorCtrl.value < 0.5 ? 1 : 0,
                      child: Text(
                        '_',
                        style: TextStyle(
                          color: cursorColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
      textAlign: widget.textAlign,
    );
  }
}

class WrappedReveal extends StatefulWidget {
  final bool active;
  final int index;
  final Widget child;

  const WrappedReveal({
    super.key,
    required this.active,
    this.index = 0,
    required this.child,
  });

  @override
  State<WrappedReveal> createState() => _WrappedRevealState();
}

class _WrappedRevealState extends State<WrappedReveal> {
  bool _shown = false;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    if (widget.active) _schedule();
  }

  void _schedule() {
    _delayTimer?.cancel();
    final delayMs = WrappedMotionTokens.blockStagger.inMilliseconds * widget.index;
    _delayTimer = Timer(Duration(milliseconds: delayMs), () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void didUpdateWidget(covariant WrappedReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _schedule();
    } else if (!widget.active && oldWidget.active) {
      _delayTimer?.cancel();
      if (_shown) setState(() => _shown = false);
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (wrappedAnimationsDisabled(context)) return widget.child;

    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: WrappedMotionTokens.blockFade,
      curve: WrappedMotionTokens.easeOutCubic,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : const Offset(0, 0.08),
        duration: WrappedMotionTokens.blockFade,
        curve: WrappedMotionTokens.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
