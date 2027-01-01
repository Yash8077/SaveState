import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import 'ui/screens/home_screen.dart';
import 'ui/screens/discover_screen.dart';
import 'ui/screens/library_screen.dart';
import 'ui/screens/stats_screen.dart';
import 'ui/screens/trophies_screen.dart';
import 'ui/screens/trophy_game_details_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/game_details_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'ui/screens/wrapped_screen.dart';
import 'ui/open_game.dart';
import 'ui/widgets/app_shell.dart';
import 'models/types.dart';

final _rootKey = GlobalKey<NavigatorState>();

CustomTransitionPage<void> _tabPage(GoRouterState state, Widget child) {
  return NoTransitionPage<void>(key: state.pageKey, child: child);
}

final router = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/', pageBuilder: (context, state) => _tabPage(state, const HomeScreen())),
        GoRoute(
          path: '/discover',
          pageBuilder: (context, state) => _tabPage(state, DiscoverScreen(
            q: state.uri.queryParameters['q'],
            focus: state.uri.queryParameters['focus'] == '1',
          )),
        ),
        GoRoute(
          path: '/search',
          redirect: (context, state) {
            final q = state.uri.queryParameters['q'];
            if (q != null && q.isNotEmpty) return '/discover?q=$q';
            return '/discover';
          },
        ),
        GoRoute(path: '/library', pageBuilder: (context, state) => _tabPage(state, const LibraryScreen())),
        GoRoute(path: '/stats', pageBuilder: (context, state) => _tabPage(state, const StatsScreen())),
        GoRoute(path: '/trophies', pageBuilder: (context, state) => _tabPage(state, const TrophiesScreen())),
      ],
    ),
    GoRoute(path: '/login', parentNavigatorKey: _rootKey, builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/settings', parentNavigatorKey: _rootKey, builder: (context, state) => const SettingsScreen()),
    GoRoute(path: '/profile', parentNavigatorKey: _rootKey, builder: (context, state) => const ProfileScreen()),
    GoRoute(
      path: '/wrapped',
      parentNavigatorKey: _rootKey,
      builder: (context, state) {
        final rawYear = int.tryParse(state.uri.queryParameters['year'] ?? '');
        final year = (rawYear != null && rawYear >= 2000 && rawYear <= 2100)
            ? rawYear
            : null;
        return WrappedScreen(initialYear: year);
      },
    ),
    GoRoute(
      path: '/trophies/:catalogId',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => TrophyGameDetailsScreen(
        catalogId: state.pathParameters['catalogId']!,
      ),
    ),
    GoRoute(
      path: '/game/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (context, state) {
        final extra = state.extra;
        CatalogGame? preview;
        String? heroTag;
        if (extra is GameRouteArgs) {
          preview = extra.preview;
          heroTag = extra.heroTag;
        } else if (extra is CatalogGame) {
          preview = extra;
        }
        return CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 340),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
              return child;
            }
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(opacity: curved, child: child);
          },
          child: GameDetailsScreen(
            id: state.pathParameters['id']!,
            preview: preview,
            heroTag: heroTag,
          ),
        );
      },
    ),
  ],
);
