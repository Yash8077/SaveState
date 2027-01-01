import 'package:flutter/material.dart';

/// Exposes the screen-space bounds of a [FloatingScrollHeader]'s scrolling
/// body so overlay transitions (like Hero flights) can clip cleanly beneath
/// the sticky title bar instead of painting over it.
class FloatingHeaderBounds extends InheritedWidget {
  final GlobalKey bodyKey;

  const FloatingHeaderBounds({
    super.key,
    required this.bodyKey,
    required super.child,
  });

  /// Returns the current global [Rect] of the scrolling body below the sticky
  /// header, or `null` when no [FloatingScrollHeader] wraps [context].
  static Rect? bodyRectOf(BuildContext context) {
    final widget =
        context.getInheritedWidgetOfExactType<FloatingHeaderBounds>();
    final ro = widget?.bodyKey.currentContext?.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return null;
    final topLeft = ro.localToGlobal(Offset.zero);
    return topLeft & ro.size;
  }

  @override
  bool updateShouldNotify(covariant FloatingHeaderBounds oldWidget) =>
      oldWidget.bodyKey != bodyKey;
}

/// Sticky page title above a scrolling body.
///
/// Laid out as a column so the list never paints through the title or into
/// the status bar (a stack + measured inset was leaking overscroll).
class FloatingScrollHeader extends StatefulWidget {
  final Widget header;
  final Widget body;
  final Color backgroundColor;

  const FloatingScrollHeader({
    super.key,
    required this.header,
    required this.body,
    required this.backgroundColor,
  });

  @override
  State<FloatingScrollHeader> createState() => _FloatingScrollHeaderState();
}

class _FloatingScrollHeaderState extends State<FloatingScrollHeader> {
  final GlobalKey _bodyKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: widget.backgroundColor,
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.header,
          Expanded(
            child: ClipRect(
              key: _bodyKey,
              child: FloatingHeaderBounds(
                bodyKey: _bodyKey,
                child: widget.body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
