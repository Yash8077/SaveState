import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pill_nav.dart';
import 'update_sheet.dart';

const _destinations = <PillDestination>[
  PillDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    label: 'Home',
  ),
  PillDestination(
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore_rounded,
    label: 'Discover',
  ),
  PillDestination(
    icon: Icons.library_books_outlined,
    selectedIcon: Icons.library_books_rounded,
    label: 'Library',
  ),
  PillDestination(
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart_rounded,
    label: 'Stats',
  ),
  PillDestination(
    icon: Icons.emoji_events_outlined,
    selectedIcon: Icons.emoji_events_rounded,
    label: 'Trophies',
  ),
];

class AppShell extends StatefulWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  static int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    if (location == '/') return 0;
    if (location.startsWith('/discover') || location.startsWith('/search')) {
      return 1;
    }
    if (location.startsWith('/library')) return 2;
    if (location.startsWith('/stats')) return 3;
    if (location.startsWith('/trophies')) return 4;
    return 0;
  }

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _navExpanded = true;
  double _scrollAccum = 0;

  void _setNavExpanded(bool next) {
    if (_navExpanded == next || !mounted) return;
    setState(() => _navExpanded = next);
  }

  void _onItemTapped(int index, BuildContext context) {
    _scrollAccum = 0;
    _setNavExpanded(true);
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/discover');
      case 2:
        context.go('/library');
      case 3:
        context.go('/stats');
      case 4:
        context.go('/trophies');
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is ScrollStartNotification) {
      _scrollAccum = 0;
      return false;
    }
    if (notification is! ScrollUpdateNotification) return false;
    if (notification.metrics.maxScrollExtent <= 0) return false;

    final pixels = notification.metrics.pixels;
    final max = notification.metrics.maxScrollExtent;
    final delta = notification.scrollDelta ?? 0;

    if (pixels <= 16) {
      _scrollAccum = 0;
      _setNavExpanded(true);
      return false;
    }
    // Ignore rubber-band bounce past the bottom edge.
    if (pixels >= max) return false;

    if ((delta > 0 && _scrollAccum < 0) || (delta < 0 && _scrollAccum > 0)) {
      _scrollAccum = 0;
    }
    _scrollAccum += delta;

    if (_scrollAccum > 20 && pixels > 24 && _navExpanded) {
      _scrollAccum = 0;
      _setNavExpanded(false);
    } else if (_scrollAccum < -16 && !_navExpanded) {
      _scrollAccum = 0;
      _setNavExpanded(true);
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    if (kIsWeb) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      await checkAndShowUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final index = AppShell._calculateSelectedIndex(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final systemPadding = MediaQuery.paddingOf(context);

    final pill = PillNav(
      axis: wide ? Axis.vertical : Axis.horizontal,
      index: index,
      destinations: _destinations,
      expanded: wide ? true : _navExpanded,
      onSelect: (i) => _onItemTapped(i, context),
    );

    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _scrollAccum = 0;
        _setNavExpanded(true);
        context.go('/');
      },
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            // Pages fill the screen so covers draw behind the floating pill.
            // Do not inset the stack — that left a solid bar under the nav.
            Positioned.fill(
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: Padding(
                  padding: EdgeInsets.only(left: wide ? 84 : 0),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.035),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(
                        GoRouterState.of(context).uri.path,
                      ),
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: wide ? null : 0,
              top: wide ? 0 : null,
              bottom: wide ? 0 : 8 + systemPadding.bottom,
              child: wide
                  ? Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Center(child: pill),
                    )
                  : Align(
                      alignment: Alignment.bottomCenter,
                      child: UnconstrainedBox(child: pill),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
