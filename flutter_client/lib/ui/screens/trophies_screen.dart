import 'package:cached_network_image/cached_network_image.dart';
import 'package:expressive_refresh/expressive_refresh.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/artwork_resolver.dart';
import '../../models/types.dart';
import '../../services/api_client.dart';
import '../auth_ready_load.dart';
import '../widgets/account_sheet.dart';
import '../widgets/floating_scroll_header.dart';
import '../widgets/m3_progress.dart';
import '../widgets/pill_nav.dart';
import '../widgets/trophy_tier.dart';

class TrophiesScreen extends StatefulWidget {
  const TrophiesScreen({super.key});

  @override
  State<TrophiesScreen> createState() => _TrophiesScreenState();
}

class _TrophiesScreenState extends State<TrophiesScreen> with AuthReadyLoad {
  Map<String, dynamic> _response = const {};
  bool _isLoading = true;
  bool _isAuthError = false;
  String _errorMessage = '';
  String _titleQuery = '';
  _TrophySort _sort = _TrophySort.unfinishedFirst;
  final GlobalKey<PopupMenuButtonState<_TrophySort>> _sortMenuKey =
      GlobalKey<PopupMenuButtonState<_TrophySort>>();

  @override
  void onAuthReady(bool signedIn) {
    if (signedIn) {
      _fetch();
      return;
    }
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isAuthError = true;
      _errorMessage = '';
    });
  }

  Future<void> _fetch({bool force = false}) async {
    setState(() {
      _isLoading = true;
      _isAuthError = false;
      _errorMessage = '';
    });
    try {
      final response =
          await context.read<ApiClient>().getTrophyProgress(force: force);
      if (!mounted) return;
      setState(() {
        _response = response;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isAuthError = e.status == 401;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  List<Map<String, dynamic>> get _games {
    final raw = _response['games'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Map<String, dynamic> get _summary {
    final raw = _response['summary'];
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return const {};
  }

  List<Map<String, dynamic>> get _filteredGames {
    final needle = _titleQuery.trim().toLowerCase();
    final list = _games.where((game) {
      if (needle.isEmpty) return true;
      final title = game['title']?.toString().toLowerCase() ?? '';
      return title.contains(needle);
    }).toList();
    list.sort((a, b) {
      switch (_sort) {
        case _TrophySort.completionDesc:
          return _double(b['percentage']).compareTo(_double(a['percentage']));
        case _TrophySort.completionAsc:
          return _double(a['percentage']).compareTo(_double(b['percentage']));
        case _TrophySort.nameAsc:
          return (a['title']?.toString() ?? '')
              .toLowerCase()
              .compareTo((b['title']?.toString() ?? '').toLowerCase());
        case _TrophySort.nameDesc:
          return (b['title']?.toString() ?? '')
              .toLowerCase()
              .compareTo((a['title']?.toString() ?? '').toLowerCase());
        case _TrophySort.unfinishedFirst:
          final aDone = _int(a['earned']) >= _int(a['total']) && _int(a['total']) > 0;
          final bDone = _int(b['earned']) >= _int(b['total']) && _int(b['total']) > 0;
          if (aDone != bDone) return aDone ? 1 : -1;
          return _double(b['percentage']).compareTo(_double(a['percentage']));
      }
    });
    return list;
  }

  int _int(dynamic value) => (value as num?)?.toInt() ?? 0;
  double _double(dynamic value) => (value as num?)?.toDouble() ?? 0;
  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        bottom: false,
        child: FloatingScrollHeader(
          backgroundColor: scheme.surface,
          header: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Trophies',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Your trophy journey, game by game',
                            style: TextStyle(
                              color: scheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AccountAvatarButton(size: 38),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) =>
                            setState(() => _titleQuery = value),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search your games',
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: scheme.surfaceContainerHigh,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: Material(
                        color: scheme.surfaceContainerHigh,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            // Hidden trigger: owns the menu logic, but we open
                            // it programmatically via the visible IconButton
                            // below so we control exactly when it opens and
                            // can unfocus the search field first.
                            PopupMenuButton<_TrophySort>(
                              key: _sortMenuKey,
                              initialValue: _sort,
                              position: PopupMenuPosition.under,
                              offset: const Offset(0, 8),
                              icon: const SizedBox(width: 48, height: 48),
                              color: scheme.surfaceContainerHigh,
                              surfaceTintColor: Colors.transparent,
                              elevation: 6,
                              shadowColor: Colors.black.withOpacity(0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(
                                  color: scheme.outlineVariant.withOpacity(0.3),
                                ),
                              ),
                              padding: EdgeInsets.zero,
                              onSelected: (value) =>
                                  setState(() => _sort = value),
                              itemBuilder: (context) => [
                                for (final option in _TrophySort.values)
                                  PopupMenuItem(
                                    value: option,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 22,
                                          child: _sort == option
                                              ? Icon(
                                                  Icons.check_rounded,
                                                  size: 18,
                                                  color: scheme.primary,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          option.icon,
                                          size: 18,
                                          color: _sort == option
                                              ? scheme.primary
                                              : scheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          option.label,
                                          style: TextStyle(
                                            fontWeight: _sort == option
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: _sort == option
                                                ? scheme.primary
                                                : scheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            Positioned.fill(
                              child: Tooltip(
                                message: 'Sort',
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    _sortMenuKey.currentState?.showButtonMenu();
                                  },
                                  child: const Icon(Icons.sort_rounded),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: _buildBody(theme, scheme),
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme scheme) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            M3Loading(),
            SizedBox(height: 14),
            Text('Loading your trophies…'),
          ],
        ),
      );
    }

    if (_isAuthError) {
      return _messageState(
        theme,
        scheme,
        Icons.lock_outline_rounded,
        'Sign in to view your trophies',
        'Recovered PlayStation trophies are shown here.',
        'Sign In',
        () => context.push('/login'),
      );
    }

    if (_errorMessage.isNotEmpty && _response.isEmpty) {
      return _messageState(
        theme,
        scheme,
        Icons.cloud_off_rounded,
        'Couldn’t load trophies',
        _errorMessage,
        'Try Again',
        () => _fetch(),
      );
    }

    final games = _games;
    final filtered = _filteredGames;
    final hasQuery = _titleQuery.trim().isNotEmpty;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    if (wide) {
      return ExpressiveRefreshIndicator(
        onRefresh: () => _fetch(force: true),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 380,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 24),
                children: [
                  _buildSummary(theme, scheme),
                  const SizedBox(height: 12),
                  _landscapeSideCard(theme, scheme, games),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(8, 8, 16, 24),
                      children: [
                        hasQuery
                            ? _noMatchesState(theme, scheme)
                            : _emptyState(theme, scheme),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(8, 8, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _gameCard(theme, scheme, filtered[index]),
                    ),
            ),
          ],
        ),
      );
    }

    return ExpressiveRefreshIndicator(
      onRefresh: () => _fetch(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + floatingPillClearance(context)),
        children: [
          _buildSummary(theme, scheme),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            hasQuery ? _noMatchesState(theme, scheme) : _emptyState(theme, scheme)
          else
            ...filtered.map(
              (game) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _gameCard(theme, scheme, game),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummary(
    ThemeData theme,
    ColorScheme scheme,
  ) {
    final earned = _int(_summary['earned']);
    final total = _int(_summary['total']);
    final percentage = _double(_summary['percentage']);
    final games = _int(_summary['games']);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'OVERALL PROGRESS',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$earned/$total',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary.withOpacity(0.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'across $games ${games == 1 ? 'game' : 'games'}',
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : percentage / 100,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final type in trophyTiers)
                  TrophyTierCount(
                    type: type,
                    value: '${_int(_summary[type])}',
                    iconSize: 22,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _landscapeSideCard(
    ThemeData theme,
    ColorScheme scheme,
    List<Map<String, dynamic>> games,
  ) {
    final closest = games
        .where((game) => _int(game['earned']) < _int(game['total']))
        .toList()
      ..sort(
        (a, b) => _double(b['percentage']).compareTo(_double(a['percentage'])),
      );
    final rows = closest.take(5).toList();

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CLOSEST TO PLATINUM',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Every tracked game is complete.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              )
            else
              for (final game in rows) _sideGameRow(scheme, game),
          ],
        ),
      ),
    );
  }

  Widget _sideGameRow(
    ColorScheme scheme,
    Map<String, dynamic> game,
  ) {
    final catalogId = game['catalogId']?.toString();
    final artwork = resolveGameArtwork(
      coverUrl: game['coverUrl']?.toString() ?? game['cover_url']?.toString(),
      headerUrl: game['headerUrl']?.toString() ?? game['header_url']?.toString(),
      capsuleUrl:
          game['capsuleUrl']?.toString() ?? game['capsule_url']?.toString(),
      catalogId: catalogId,
    );
    final cover = artwork.coverUrl;
    final title = game['title']?.toString() ?? 'Unknown game';
    final percent = _double(game['percentage']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: catalogId == null || catalogId.isEmpty
            ? null
            : () => context.push('/trophies/$catalogId'),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 44,
                height: 44,
                child: cover == null || cover.isEmpty
                    ? ColoredBox(color: scheme.surfaceContainerHighest)
                    : CachedNetworkImage(imageUrl: cover, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${percent.toStringAsFixed(0)}%',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gameCard(
    ThemeData theme,
    ColorScheme scheme,
    Map<String, dynamic> game,
  ) {
    final title = game['title']?.toString() ?? 'Unknown game';
    final catalogId = game['catalogId']?.toString();
    final artwork = resolveGameArtwork(
      coverUrl: game['coverUrl']?.toString() ?? game['cover_url']?.toString(),
      headerUrl: game['headerUrl']?.toString() ?? game['header_url']?.toString(),
      capsuleUrl:
          game['capsuleUrl']?.toString() ?? game['capsule_url']?.toString(),
      catalogId: catalogId,
    );
    final cover = artwork.coverUrl;
    final earned = _int(game['earned']);
    final total = _int(game['total']);
    final percentage = _double(game['percentage']);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: catalogId == null || catalogId.isEmpty
            ? null
            : () => context.push('/trophies/$catalogId'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 76,
                  height: 104,
                  child: cover == null || cover.isEmpty
                      ? ColoredBox(color: scheme.surfaceContainerHighest)
                      : CachedNetworkImage(
                          imageUrl: cover,
                          fit: isLandscapeArt(cover)
                              ? BoxFit.contain
                              : BoxFit.cover,
                          errorWidget: (_, __, ___) => ColoredBox(
                            color: scheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.videogame_asset_outlined,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$earned/$total trophies',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : percentage / 100,
                        minHeight: 7,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final type in trophyTiers)
                          Expanded(
                            child: _typeChip(type, _map(game[type])),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeChip(String type, Map<String, dynamic> count) {
    final earned = _int(count['earned']);
    return TrophyTierCount(
      type: type,
      value: '$earned',
      iconSize: 34,
      stacked: true,
    );
  }

  Widget _emptyState(ThemeData theme, ColorScheme scheme) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 42,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 14),
            Text(
              'No trophies synced yet',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Run the SaveState PS5 payload once to import locally earned trophies.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noMatchesState(ThemeData theme, ColorScheme scheme) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 42,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 14),
            Text(
              'No games match “${_titleQuery.trim()}”',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try a different search or clear it to see all games.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageState(
    ThemeData theme,
    ColorScheme scheme,
    IconData icon,
    String title,
    String message,
    String action,
    VoidCallback onPressed,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: scheme.primary),
            const SizedBox(height: 18),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            FilledButton.tonalIcon(
              onPressed: onPressed,
              icon: Icon(
                action == 'Sign In'
                    ? Icons.login_rounded
                    : Icons.refresh_rounded,
              ),
              label: Text(action),
            ),
          ],
        ),
      ),
    );
  }
}

enum _TrophySort { unfinishedFirst, completionDesc, completionAsc, nameAsc, nameDesc }

extension on _TrophySort {
  String get label {
    switch (this) {
      case _TrophySort.unfinishedFirst:
        return 'Closest to Platinum';
      case _TrophySort.completionDesc:
        return 'Most complete';
      case _TrophySort.completionAsc:
        return 'Least complete';
      case _TrophySort.nameAsc:
        return 'Name A–Z';
      case _TrophySort.nameDesc:
        return 'Name Z–A';
    }
  }

  IconData get icon {
    switch (this) {
      case _TrophySort.unfinishedFirst:
        return Icons.emoji_events_outlined;
      case _TrophySort.completionDesc:
        return Icons.trending_up_rounded;
      case _TrophySort.completionAsc:
        return Icons.trending_down_rounded;
      case _TrophySort.nameAsc:
      case _TrophySort.nameDesc:
        return Icons.sort_by_alpha_rounded;
    }
  }
}
