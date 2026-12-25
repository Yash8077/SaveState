import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'wrapped_motion.dart';
import 'wrapped_palette.dart';
import 'wrapped_tokens.dart';

class YieldingCarouselPhysics extends ClampingScrollPhysics {
  const YieldingCarouselPhysics({super.parent});

  @override
  YieldingCarouselPhysics applyTo(ScrollPhysics? ancestor) =>
      YieldingCarouselPhysics(parent: buildParent(ancestor));

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (value < position.minScrollExtent) {
      return value - position.minScrollExtent;
    }
    if (value > position.maxScrollExtent) {
      return value - position.maxScrollExtent;
    }
    return 0.0;
  }
}

class WrappedCarousel extends StatefulWidget {
  final String label;
  final int itemCount;
  final double itemFraction;
  final double height;
  final Color progressColor;
  final WrappedPalette palette;
  final bool onHero;
  final void Function(void Function(int idx) jump)? onReady;
  final Widget Function(BuildContext context, int index, double parallaxPx)
      itemBuilder;

  const WrappedCarousel({
    super.key,
    required this.label,
    required this.itemCount,
    required this.height,
    required this.progressColor,
    required this.palette,
    this.itemFraction = 0.68,
    this.onHero = false,
    this.onReady,
    required this.itemBuilder,
  });

  @override
  State<WrappedCarousel> createState() => _WrappedCarouselState();
}

class _WrappedCarouselState extends State<WrappedCarousel> {
  late PageController _ctrl;
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = PageController(viewportFraction: widget.itemFraction);
    _ctrl.addListener(_onScroll);
    widget.onReady?.call(_jumpTo);
  }

  @override
  void didUpdateWidget(covariant WrappedCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.itemFraction - widget.itemFraction).abs() > 0.01) {
      final maxIdx = math.max(0, widget.itemCount - 1);
      final keepPage = _page.round().clamp(0, maxIdx).toInt();
      _ctrl.removeListener(_onScroll);
      _ctrl.dispose();
      _ctrl = PageController(
        viewportFraction: widget.itemFraction,
        initialPage: keepPage,
      );
      _ctrl.addListener(_onScroll);
      _page = keepPage.toDouble();
    }
  }

  void _onScroll() {
    if (!_ctrl.hasClients || !mounted) return;
    setState(() => _page = _ctrl.page ?? 0);
  }

  void _jumpTo(int index) {
    if (!_ctrl.hasClients || widget.itemCount == 0) return;
    final target = index.clamp(0, widget.itemCount - 1).toInt();
    final disabled = wrappedAnimationsDisabled(context);
    if (disabled) {
      _ctrl.jumpToPage(target);
    } else {
      _ctrl.animateToPage(
        target,
        duration: const Duration(milliseconds: 340),
        curve: WrappedMotionTokens.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onScroll);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = wrappedAnimationsDisabled(context);
    final activeIdx =
        widget.itemCount <= 0 ? 0 : _page.round().clamp(0, widget.itemCount - 1).toInt();
    final remaining =
        (widget.itemCount - 1 - activeIdx).clamp(0, widget.itemCount).toInt();
    final progress =
        widget.itemCount <= 1 ? 1.0 : (_page / (widget.itemCount - 1)).clamp(0.14, 1.0);
    final borderCol = widget.onHero ? widget.palette.heroBorder : widget.palette.border;
    final panelCol = widget.onHero ? widget.palette.heroBg : widget.palette.panelHigh;
    final textCol = widget.onHero ? widget.palette.heroText : widget.palette.text;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _jumpTo(activeIdx - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _jumpTo(activeIdx + 1),
      },
      child: Semantics(
        label: '${widget.label}, card ${activeIdx + 1} of ${widget.itemCount}',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: widget.height,
              child: PageView.builder(
                controller: _ctrl,
                physics: const YieldingCarouselPhysics(),
                itemCount: widget.itemCount,
                itemBuilder: (context, idx) {
                  final delta = (idx - _page).clamp(-1.0, 1.0);
                  final proximity = (1 - delta.abs()).clamp(0.0, 1.0);
                  final scale = disabled
                      ? 1.0
                      : WrappedMotionTokens.carouselNeighborScale +
                          (WrappedMotionTokens.carouselCenterScale -
                                  WrappedMotionTokens.carouselNeighborScale) *
                              proximity;
                  final opacity = WrappedMotionTokens.carouselNeighborOpacity +
                      (1.0 - WrappedMotionTokens.carouselNeighborOpacity) *
                          proximity;
                  final parallax = disabled
                      ? 0.0
                      : -delta * WrappedMotionTokens.carouselParallaxPx;

                  return GestureDetector(
                    onTap: idx != activeIdx ? () => _jumpTo(idx) : null,
                    child: Center(
                      child: Opacity(
                        opacity: opacity,
                        child: Transform.scale(
                          scale: scale,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: widget.itemBuilder(context, idx, parallax),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.itemCount > 1) ...[
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Row(
                  children: [
                    _arrowButton(
                      tooltip: 'Previous ${widget.label}',
                      icon: Icons.arrow_back_rounded,
                      enabled: activeIdx > 0,
                      onPressed: () => _jumpTo(activeIdx - 1),
                      bg: panelCol,
                      border: borderCol,
                      fg: textCol,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 6,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: borderCol.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: progress,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: widget.progressColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _arrowButton(
                      tooltip: 'Advance ${widget.label}',
                      icon: Icons.arrow_forward_rounded,
                      enabled: activeIdx < widget.itemCount - 1,
                      onPressed: () => _jumpTo(activeIdx + 1),
                      bg: panelCol,
                      border: borderCol,
                      fg: textCol,
                    ),
                    if (remaining > 0) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => _jumpTo(activeIdx + 1),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: WrappedMotionTokens.minTapTarget,
                            minHeight: WrappedMotionTokens.minTapTarget,
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: panelCol,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: widget.progressColor),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.palette.accentA,
                                  offset: const Offset(-2, 0),
                                ),
                                BoxShadow(
                                  color: widget.palette.accentC,
                                  offset: const Offset(2, 0),
                                ),
                              ],
                            ),
                            child: Text(
                              '+$remaining',
                              style: TextStyle(
                                color: textCol,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _arrowButton({
    required String tooltip,
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
    required Color bg,
    required Color border,
    required Color fg,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: enabled ? onPressed : null,
      constraints: const BoxConstraints(
        minWidth: WrappedMotionTokens.minTapTarget,
        minHeight: WrappedMotionTokens.minTapTarget,
      ),
      style: IconButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        side: BorderSide(color: border),
      ),
      icon: Icon(icon, size: 18),
    );
  }
}
