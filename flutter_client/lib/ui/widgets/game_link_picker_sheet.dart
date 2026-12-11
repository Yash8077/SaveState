import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/types.dart';
import '../../services/api_client.dart';
import 'm3_progress.dart';

String _cleanInitialQuery(String raw) {
  return raw
      .replaceAll(RegExp(r'[™®©]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

Future<T?> showGameLinkPickerSheet<T>({
  required BuildContext context,
  required String entryTitle,
  String? subtitle,
  String? currentCatalogId,
  String? currentLinkedTitle,
  required Future<T> Function(CatalogGame picked) onSelect,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => _GameLinkPickerSheet<T>(
      entryTitle: entryTitle,
      subtitle: subtitle,
      currentCatalogId: currentCatalogId,
      currentLinkedTitle: currentLinkedTitle,
      onSelect: onSelect,
    ),
  );
}

class _GameLinkPickerSheet<T> extends StatefulWidget {
  final String entryTitle;
  final String? subtitle;
  final String? currentCatalogId;
  final String? currentLinkedTitle;
  final Future<T> Function(CatalogGame picked) onSelect;

  const _GameLinkPickerSheet({
    required this.entryTitle,
    this.subtitle,
    this.currentCatalogId,
    this.currentLinkedTitle,
    required this.onSelect,
  });

  @override
  State<_GameLinkPickerSheet<T>> createState() =>
      _GameLinkPickerSheetState<T>();
}

class _GameLinkPickerSheetState<T> extends State<_GameLinkPickerSheet<T>> {
  late final TextEditingController _controller;
  Timer? _debounce;
  List<CatalogGame> _results = const [];
  bool _searching = false;
  bool _saving = false;
  String? _searchError;
  String? _saveError;
  int _searchGen = 0;

  @override
  void initState() {
    super.initState();
    final initial = _cleanInitialQuery(widget.entryTitle);
    _controller = TextEditingController(text: initial);
    if (initial.length >= 2) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _runSearch(initial);
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final q = value.trim();
    if (q.length < 2) {
      _searchGen++;
      setState(() {
        _results = const [];
        _searching = false;
        _searchError = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) _runSearch(q);
    });
  }

  Future<void> _runSearch(String query) async {
    final gen = ++_searchGen;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final games = await context.read<ApiClient>().searchGames(query);
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _results = games;
        _searching = false;
      });
    } catch (e) {
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _searching = false;
        _searchError = e.toString();
      });
    }
  }

  Future<void> _pick(CatalogGame game) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final result = await widget.onSelect(game);
      if (mounted) Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final linkedLabel = widget.currentLinkedTitle ?? widget.currentCatalogId;
    final subtitleParts = <String>[
      if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
        widget.subtitle!,
      linkedLabel != null && linkedLabel.isNotEmpty
          ? 'Currently linked: $linkedLabel'
          : 'Not linked yet',
    ];
    final query = _controller.text.trim();
    final height = MediaQuery.sizeOf(context).height * 0.78;

    return PopScope(
      canPop: !_saving,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CHANGE LINKED GAME',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.entryTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitleParts.join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _controller,
                enabled: !_saving,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  final q = value.trim();
                  if (q.length >= 2) _runSearch(q);
                },
                decoration: InputDecoration(
                  hintText: 'Search catalog by game title…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  filled: true,
                  fillColor: cs.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_saveError != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cs.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _saveError!,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onErrorContainer,
                    ),
                  ),
                ),
              ],
              if (_saving) ...[
                const SizedBox(height: 10),
                const M3LinearProgress(minHeight: 2),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: _buildBody(cs, query),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ColorScheme cs, String query) {
    if (query.length < 2) {
      return Center(
        child: Text(
          'Type at least 2 characters to search the catalog.',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }

    if (_searching) {
      return const Center(child: M3Loading());
    }

    if (_searchError != null) {
      return Center(
        child: Text(
          'Catalog search failed: $_searchError',
          textAlign: TextAlign.center,
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Text(
          'No catalog games matched “$query”.',
          textAlign: TextAlign.center,
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }

    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final game = _results[index];
        final cover = game.artUrl;
        final isCurrent = game.id == widget.currentCatalogId;
        final metaParts = <String>[
          if (game.platforms.isNotEmpty) game.platforms.take(3).join(', '),
          if (game.metacritic != null)
            '★ ${(game.metacritic! / 10).toStringAsFixed(1)}',
        ];

        return Material(
          color: isCurrent
              ? cs.primaryContainer.withOpacity(0.45)
              : cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _saving ? null : () => _pick(game),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 42,
                      height: 58,
                      child: cover != null
                          ? CachedNetworkImage(
                              imageUrl: cover,
                              fit: BoxFit.cover,
                            )
                          : ColoredBox(
                              color: cs.surfaceContainerHighest,
                              child: Icon(
                                Icons.sports_esports_rounded,
                                size: 18,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          metaParts.isEmpty ? game.id : metaParts.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isCurrent ? cs.primary : cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isCurrent ? Icons.check_rounded : Icons.link_rounded,
                          size: 14,
                          color: isCurrent ? cs.onPrimary : cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isCurrent ? 'Linked' : 'Link',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                isCurrent ? cs.onPrimary : cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
