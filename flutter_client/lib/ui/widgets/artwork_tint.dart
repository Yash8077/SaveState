import 'dart:collection';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/theme_controller.dart';

/// Cached, deduplicated per-artwork Material 3 ColorScheme extractor.
///
/// Uses Flutter's built-in [ColorScheme.fromImageProvider] against a tiny
/// 32x32 resized thumbnail so scrolling rails stay smooth with zero new deps.
class ArtworkTintCache {
  static const int _maxEntries = 160;
  static final LinkedHashMap<String, ColorScheme> _cache =
      LinkedHashMap<String, ColorScheme>();
  static final Map<String, Future<ColorScheme?>> _inflight = {};

  static String _key(String url, Brightness brightness) =>
      '${brightness.name}|${url.trim()}';

  static ColorScheme? getCached(String? url, Brightness brightness) {
    if (url == null || url.trim().isEmpty) return null;
    final key = _key(url, brightness);
    final hit = _cache.remove(key);
    if (hit != null) _cache[key] = hit;
    return hit;
  }

  static Future<ColorScheme?> load(String url, Brightness brightness) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return Future.value(null);
    final key = _key(trimmed, brightness);
    final hit = getCached(trimmed, brightness);
    if (hit != null) return Future.value(hit);
    final existing = _inflight[key];
    if (existing != null) return existing;

    final future = () async {
      try {
        final scheme = await ColorScheme.fromImageProvider(
          provider: ResizeImage(
            CachedNetworkImageProvider(trimmed),
            width: 32,
            height: 32,
          ),
          brightness: brightness,
        );
        if (_cache.length >= _maxEntries) {
          _cache.remove(_cache.keys.first);
        }
        _cache[key] = scheme;
        return scheme;
      } catch (_) {
        return null;
      } finally {
        _inflight.remove(key);
      }
    }();
    _inflight[key] = future;
    return future;
  }
}

/// Resolves an optional cover-art [ColorScheme] when [ThemeController.perGameDynamicColor]
/// is enabled. When disabled, does zero network or decode work and passes `null`.
class ArtworkTintBuilder extends StatefulWidget {
  final String? imageUrl;
  final Widget Function(BuildContext context, ColorScheme? artworkScheme)
      builder;

  const ArtworkTintBuilder({
    super.key,
    required this.imageUrl,
    required this.builder,
  });

  @override
  State<ArtworkTintBuilder> createState() => _ArtworkTintBuilderState();
}

class _ArtworkTintBuilderState extends State<ArtworkTintBuilder> {
  ColorScheme? _scheme;
  String? _loadedKey;

  ColorScheme? _resolve(bool enabled, Brightness brightness) {
    final url = widget.imageUrl?.trim();
    if (!enabled || url == null || url.isEmpty) {
      _scheme = null;
      _loadedKey = null;
      return null;
    }
    final key = '${brightness.name}|$url';
    final cached = ArtworkTintCache.getCached(url, brightness);
    if (cached != null) {
      _loadedKey = key;
      _scheme = cached;
      return cached;
    }
    if (_loadedKey != key) {
      _loadedKey = key;
      _scheme = null;
      ArtworkTintCache.load(url, brightness).then((result) {
        if (!mounted || _loadedKey != key || result == null) return;
        setState(() => _scheme = result);
      });
    }
    return _scheme;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = context.select<ThemeController, bool>(
      (t) => t.perGameDynamicColor,
    );
    final brightness = Theme.of(context).colorScheme.brightness;
    return widget.builder(context, _resolve(enabled, brightness));
  }
}
