import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../because.dart';
import '../models/types.dart';

class ApiException implements Exception {
  final int status;
  final String message;
  ApiException(this.status, this.message);
  @override
  String toString() => message.isEmpty ? 'HTTP $status' : message;
}

class AuthUser {
  final String id;
  final String email;
  final String name;
  final String? image;
  AuthUser({required this.id, required this.email, required this.name, this.image});
  AuthUser copyWith({String? name, String? image}) => AuthUser(id: id, email: email, name: name ?? this.name, image: image ?? this.image);
  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'name': name, 'image': image};
  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(id: json['id']?.toString() ?? '', email: json['email']?.toString() ?? '', name: json['name']?.toString() ?? '', image: json['image'] as String?);
}

class ApiClient {
  static const String origin = 'https://save-state-jade.vercel.app';
  final http.Client _client;
  String? sessionToken;
  final Map<String, CatalogDetails> _detailsCache = {};
  final Map<String, DateTime> _detailsAt = {};
  final Map<String, Future<CatalogDetails?>> _detailsInflight = {};
  final Map<String, ({DateTime at, List<FeaturedRail> rails})> _relatedCache = {};
  final Map<String, Future<List<FeaturedRail>>> _relatedInflight = {};
  List<GameEntry>? _libraryCache;
  DateTime? _libraryAt;
  List<FeaturedRail>? _featuredCache;
  DateTime? _featuredAt;
  Future<List<FeaturedRail>>? _featuredInflight;
  final Map<String, ({DateTime at, FeaturedRail rail})> _becauseCache = {};
  final Map<String, Future<FeaturedRail>> _becauseInflight = {};
  final Map<String, ({DateTime at, List<CatalogGame> games})> _searchCache = {};
  final Map<String, ({DateTime at, Map<String, dynamic> data})> _activityCache = {};
  Map<String, dynamic>? _trophyListCache;
  DateTime? _trophyListAt;
  static const _featuredTtl = Duration(minutes: 30);
  static const _becauseTtl = Duration(days: 2);
  static const _searchTtl = Duration(minutes: 10);
  static const _libraryTtl = Duration(minutes: 2);
  static const _activityTtl = Duration(minutes: 2);
  static const _trophyTtl = Duration(minutes: 2);
  static const _httpTimeout = Duration(seconds: 10);
  static const _detailsTtl = Duration(hours: 24);
  static const _relatedTtl = Duration(days: 7);
  static const _featuredDiskKey = 'cache_featured_v1';
  static const _libraryDiskKey = 'cache_library_v1';
  static const _becauseDiskKey = 'cache_because_v1';
  static const _detailsDiskKey = 'cache_details_v21';
  static const _relatedDiskKey = 'cache_related_v21';
  SharedPreferences? _prefs;
  bool _hydrated = false;
  ApiClient({http.Client? client}) : _client = client ?? http.Client();
  List<GameEntry>? get cachedLibrary => _libraryCache;
  List<FeaturedRail>? get cachedFeatured => _featuredCache;
  FeaturedRail? cachedBecause(List<BecauseSeed> seeds) {
    final key = seeds
        .where((seed) => seed.catalogId.isNotEmpty)
        .take(8)
        .map((seed) => '${seed.catalogId}:${becauseWeight(seed)}')
        .join(',');
    if (key.isEmpty) return null;
    return _becauseCache[key]?.rail;
  }

  List<FeaturedRail>? cachedRelated(String catalogId) {
    final cached = _relatedCache[catalogId];
    if (cached == null) return null;
    if (DateTime.now().difference(cached.at) >= _relatedTtl) return null;
    return cached.rails;
  }

  Future<void> hydrate() async {
    if (_hydrated) return; _hydrated = true;
    try { _prefs = await SharedPreferences.getInstance(); } catch (_) { return; }
    final featuredRaw = _prefs?.getString(_featuredDiskKey);
    if (featuredRaw != null) { try { final decoded = jsonDecode(featuredRaw); if (decoded is List) { _featuredCache = [for (final row in decoded) if (row is Map) FeaturedRail.fromJson(Map<String, dynamic>.from(row))]; _featuredAt = DateTime.now().subtract(const Duration(days: 1)); } } catch (_) {} }
    final libraryRaw = _prefs?.getString(_libraryDiskKey);
    if (libraryRaw != null) { try { final decoded = jsonDecode(libraryRaw); if (decoded is List) { _libraryCache = [for (final row in decoded) if (row is Map) GameEntry.fromJson(Map<String, dynamic>.from(row))]; _libraryAt = DateTime.now().subtract(const Duration(days: 1)); } } catch (_) {} }
    final becauseRaw = _prefs?.getString(_becauseDiskKey);
    if (becauseRaw != null) { try { final decoded = jsonDecode(becauseRaw); if (decoded is Map) { final key = decoded['key']?.toString() ?? ''; final rail = decoded['rail']; if (key.isNotEmpty && rail is Map) _becauseCache[key] = (at: DateTime.now().subtract(const Duration(days: 1)), rail: FeaturedRail.fromJson(Map<String, dynamic>.from(rail))); } } catch (_) {} }
    _hydrateTimedMap(_prefs?.getString(_detailsDiskKey), _detailsTtl, (id, at, row) {
      _detailsCache[id] = CatalogDetails.fromJson(row);
      _detailsAt[id] = at;
    });
    _hydrateTimedMap(_prefs?.getString(_relatedDiskKey), _relatedTtl, (id, at, row) {
      final rails = row['rails'];
      if (rails is! List) return;
      _relatedCache[id] = (
        at: at,
        rails: [
          for (final item in rails)
            if (item is Map) FeaturedRail.fromJson(Map<String, dynamic>.from(item)),
        ],
      );
    });
  }

  void _hydrateTimedMap(
    String? raw,
    Duration ttl,
    void Function(String id, DateTime at, Map<String, dynamic> row) apply,
  ) {
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final now = DateTime.now();
      for (final entry in decoded.entries) {
        final row = entry.value;
        if (row is! Map) continue;
        final atMs = (row['at'] as num?)?.toInt();
        if (atMs == null) continue;
        final at = DateTime.fromMillisecondsSinceEpoch(atMs);
        if (now.difference(at) >= ttl) continue;
        apply(entry.key.toString(), at, Map<String, dynamic>.from(row));
      }
    } catch (_) {}
  }

  Future<void> _persistFeatured(List<FeaturedRail> rails) async { _prefs ??= await SharedPreferences.getInstance(); await _prefs!.setString(_featuredDiskKey, jsonEncode([for (final rail in rails) rail.toJson()])); }
  Future<void> _persistLibrary(List<GameEntry> items) async { _prefs ??= await SharedPreferences.getInstance(); await _prefs!.setString(_libraryDiskKey, jsonEncode([for (final item in items) item.toJson()])); }
  Future<void> _persistBecause(String key, FeaturedRail rail) async { _prefs ??= await SharedPreferences.getInstance(); await _prefs!.setString(_becauseDiskKey, jsonEncode({'key': key, 'rail': rail.toJson()})); }
  Future<void> _persistDetails() async {
    _prefs ??= await SharedPreferences.getInstance();
    final ids = _detailsAt.keys.toList()
      ..sort((a, b) => _detailsAt[b]!.compareTo(_detailsAt[a]!));
    final out = <String, dynamic>{};
    for (final id in ids.take(40)) {
      final at = _detailsAt[id];
      final data = _detailsCache[id];
      if (at == null || data == null) continue;
      out[id] = {'at': at.millisecondsSinceEpoch, ...data.toJson()};
    }
    await _prefs!.setString(_detailsDiskKey, jsonEncode(out));
  }

  Future<void> _persistRelated() async {
    _prefs ??= await SharedPreferences.getInstance();
    final ids = _relatedCache.keys.toList()
      ..sort((a, b) => _relatedCache[b]!.at.compareTo(_relatedCache[a]!.at));
    final out = <String, dynamic>{};
    for (final id in ids.take(40)) {
      final cached = _relatedCache[id];
      if (cached == null) continue;
      out[id] = {
        'at': cached.at.millisecondsSinceEpoch,
        'rails': [for (final rail in cached.rails) rail.toJson()],
      };
    }
    await _prefs!.setString(_relatedDiskKey, jsonEncode(out));
  }
  Map<String, String> _headers({bool json = false}) { final h = <String, String>{'Accept': 'application/json', 'Origin': origin}; if (json) h['Content-Type'] = 'application/json'; final token = sessionToken; if (token != null && token.isNotEmpty) h['Authorization'] = 'Bearer $token'; return h; }
  Uri _u(String path, [Map<String, String>? q]) => Uri.parse('$origin$path').replace(queryParameters: q);

  Future<dynamic> _send(String method, Uri uri, {Object? body, bool jsonBody = false}) async {
    final headers = _headers(json: jsonBody); late final http.Response res;
    try { switch (method) { case 'GET': res = await _client.get(uri, headers: headers).timeout(_httpTimeout); break; case 'POST': res = await _client.post(uri, headers: headers, body: jsonBody ? jsonEncode(body) : body).timeout(_httpTimeout); break; case 'PATCH': res = await _client.patch(uri, headers: headers, body: jsonEncode(body)).timeout(_httpTimeout); break; case 'DELETE': res = await _client.delete(uri, headers: headers).timeout(_httpTimeout); break; default: throw ApiException(0, 'Unsupported $method'); } } on TimeoutException { throw ApiException(0, 'Request timed out'); }
    if (res.statusCode >= 400) { String message = 'HTTP ${res.statusCode}'; try { final decoded = jsonDecode(res.body); if (decoded is Map && decoded['message'] is String) message = decoded['message'] as String; else if (decoded is Map && decoded['error'] is String) message = decoded['error'] as String; } catch (_) { if (res.body.trim().isNotEmpty) message = res.body; } throw ApiException(res.statusCode, message); }
    if (res.body.isEmpty) return null; return jsonDecode(res.body);
  }

  String? _tokenFrom(dynamic data, http.Response? raw) { if (data is Map) { final top = data['token']; if (top is String && top.isNotEmpty) return top; final session = data['session']; if (session is Map && session['token'] is String) return session['token'] as String; } return null; }
  Future<List<CatalogGame>> searchGames(String query) async { final q = query.trim(); if (q.length < 2) return const []; final key = q.toLowerCase(); final cached = _searchCache[key]; if (cached != null && DateTime.now().difference(cached.at) < _searchTtl) return cached.games; final decoded = await _send('GET', _u('/api/catalog/search', {'q': q})); if (decoded is! List) return const []; final games = decoded.map((e) => CatalogGame.fromJson(e as Map<String, dynamic>)).toList(); _searchCache[key] = (at: DateTime.now(), games: games); if (_searchCache.length > 40) _searchCache.remove(_searchCache.keys.first); return games; }

  Future<List<FeaturedRail>> getFeaturedRails({bool force = false}) async { if (!force && _featuredCache != null && _featuredAt != null && DateTime.now().difference(_featuredAt!) < _featuredTtl) return _featuredCache!; final pending = _featuredInflight; if (pending != null) return pending; final future = () async { try { final decoded = await _send('GET', _u('/api/catalog/featured', {'rel': '20'})); if (decoded is! List) return const <FeaturedRail>[]; final rails = decoded.map((e) => FeaturedRail.fromJson(e as Map<String, dynamic>)).toList(); _featuredCache = rails; _featuredAt = DateTime.now(); unawaited(_persistFeatured(rails)); return rails; } finally { _featuredInflight = null; } }(); _featuredInflight = future; return future; }
  Future<FeaturedRail> getBecauseRail(List<BecauseSeed> seeds) async {
    final rows = seeds.where((seed) => seed.catalogId.isNotEmpty).take(8).toList();
    if (rows.isEmpty) return const FeaturedRail(id: 'recommended', title: 'Recommended');
    final key = rows.map((seed) => '${seed.catalogId}:${becauseWeight(seed)}').join(',');
    final cached = _becauseCache[key];
    if (cached != null && DateTime.now().difference(cached.at) < _becauseTtl) return cached.rail;
    final pending = _becauseInflight[key];
    if (pending != null) return pending;
    final future = () async {
      try {
        final decoded = await _send(
          'GET',
          _u('/api/catalog/because', {
            'seeds': rows.map((seed) => seed.catalogId).join(','),
            'names': rows.map((seed) => seed.title).join('|'),
            'status': rows.map((seed) => seed.status).join(','),
            'fav': rows.map((seed) => seed.favorite ? '1' : '0').join(','),
            'score': rows.map((seed) => seed.score?.toString() ?? '').join(','),
          }),
        );
        if (decoded is Map<String, dynamic>) {
          final rail = FeaturedRail.fromJson(decoded);
          _becauseCache[key] = (at: DateTime.now(), rail: rail);
          unawaited(_persistBecause(key, rail));
          if (_becauseCache.length > 20) _becauseCache.remove(_becauseCache.keys.first);
          return rail;
        }
        return const FeaturedRail(id: 'recommended', title: 'Recommended');
      } finally {
        _becauseInflight.remove(key);
      }
    }();
    _becauseInflight[key] = future;
    return future;
  }
  CatalogDetails _withCachedRelated(String catalogId, CatalogDetails details) {
    if (!details.relatedPending) return details;
    final related = cachedRelated(catalogId);
    if (related == null) return details;
    final merged = details.copyWith(related: related, relatedPending: false);
    _detailsCache[catalogId] = merged;
    return merged;
  }

  void _rememberDetails(String catalogId, CatalogDetails details) {
    _detailsCache[catalogId] = details;
    _detailsAt[catalogId] = DateTime.now();
    if (_detailsCache.length > 80) {
      final oldest = _detailsCache.keys.first;
      _detailsCache.remove(oldest);
      _detailsAt.remove(oldest);
    }
    unawaited(_persistDetails());
  }

  Future<CatalogDetails?> getGameDetails(String catalogId) async {
    final cached = _detailsCache[catalogId];
    final cachedAt = _detailsAt[catalogId];
    if (cached != null &&
        (cachedAt == null || DateTime.now().difference(cachedAt) < _detailsTtl)) {
      return _withCachedRelated(catalogId, cached);
    }
    final pending = _detailsInflight[catalogId];
    if (pending != null) return pending;
    final future = () async {
      try {
        final decoded = await _send(
          'GET',
          _u('/api/catalog/game', {'id': catalogId, 'rel': '21'}),
        );
        if (decoded is Map<String, dynamic>) {
          final details = _withCachedRelated(
            catalogId,
            CatalogDetails.fromJson(decoded),
          );
          _rememberDetails(catalogId, details);
          if (details.relatedPending) unawaited(getGameRelated(catalogId));
          return details;
        }
        return null;
      } finally {
        _detailsInflight.remove(catalogId);
      }
    }();
    _detailsInflight[catalogId] = future;
    return future;
  }

  Future<List<FeaturedRail>> getGameRelated(String catalogId) async {
    final cached = cachedRelated(catalogId);
    if (cached != null) return cached;
    final pending = _relatedInflight[catalogId];
    if (pending != null) return pending;
    final future = () async {
      try {
        final decoded = await _send(
          'GET',
          _u('/api/catalog/game/related', {'id': catalogId, 'rel': '21'}),
        );
        final rails = decoded is List
            ? [
                for (final row in decoded)
                  if (row is Map)
                    FeaturedRail.fromJson(Map<String, dynamic>.from(row)),
              ]
            : const <FeaturedRail>[];
        _relatedCache[catalogId] = (at: DateTime.now(), rails: rails);
        if (_relatedCache.length > 80) {
          _relatedCache.remove(_relatedCache.keys.first);
        }
        final details = _detailsCache[catalogId];
        if (details != null) {
          final nextRelated =
              rails.isNotEmpty || details.related.isEmpty ? rails : details.related;
          _rememberDetails(
            catalogId,
            details.copyWith(related: nextRelated, relatedPending: false),
          );
        }
        unawaited(_persistRelated());
        return rails;
      } finally {
        _relatedInflight.remove(catalogId);
      }
    }();
    _relatedInflight[catalogId] = future;
    return future;
  }

  void prefetchGameDetails(String catalogId) {
    if (catalogId.isEmpty) return;
    final cached = _detailsCache[catalogId];
    if (cached != null) {
      if (cached.relatedPending) unawaited(getGameRelated(catalogId));
      return;
    }
    if (_detailsInflight.containsKey(catalogId)) return;
    unawaited(getGameDetails(catalogId));
  }
  Future<List<GameEntry>> getLibrary({bool force = false}) async { if (!force && _libraryCache != null && _libraryAt != null && DateTime.now().difference(_libraryAt!) < _libraryTtl) return _libraryCache!; final decoded = await _send('GET', _u('/api/library')); List<GameEntry> items = const []; if (decoded is List) items = decoded.map((e) => GameEntry.fromJson(e as Map<String, dynamic>)).toList(); else if (decoded is Map && decoded['items'] is List) items = (decoded['items'] as List).map((e) => GameEntry.fromJson(e as Map<String, dynamic>)).toList(); _libraryCache = items; _libraryAt = DateTime.now(); unawaited(_persistLibrary(items)); return items; }
  void _invalidateLibrary() { _libraryCache = null; _libraryAt = null; unawaited(_prefs?.remove(_libraryDiskKey)); }
  Future<Map<String, dynamic>> getActivity({bool force = false, String? month}) async {
    final key = (month != null && month.isNotEmpty) ? month : 'all';
    if (!force) {
      final cached = _activityCache[key];
      if (cached != null && DateTime.now().difference(cached.at) < _activityTtl) {
        return cached.data;
      }
    }
    final q = <String, String>{'limit': '200', if (month != null && month.isNotEmpty) 'month': month};
    final decoded = await _send('GET', _u('/api/activity', q));
    if (decoded is Map) {
      final data = Map<String, dynamic>.from(decoded);
      _activityCache[key] = (at: DateTime.now(), data: data);
      return data;
    }
    throw ApiException(500, 'Invalid activity response');
  }

  Future<Map<String, dynamic>> getTrophyProgress({bool force = false}) async {
    if (!force &&
        _trophyListCache != null &&
        _trophyListAt != null &&
        DateTime.now().difference(_trophyListAt!) < _trophyTtl) {
      return _trophyListCache!;
    }
    final decoded = await _send('GET', _u('/api/trophies/list'));
    if (decoded is Map) {
      final data = Map<String, dynamic>.from(decoded);
      _trophyListCache = data;
      _trophyListAt = DateTime.now();
      return data;
    }
    throw ApiException(500, 'Invalid trophy response');
  }
  Future<Map<String, dynamic>> getGameTrophyProgress(String catalogId) async { final decoded = await _send('GET', _u('/api/trophies/game?catalogId=${Uri.encodeComponent(catalogId)}')); if (decoded is Map) return Map<String, dynamic>.from(decoded); throw ApiException(500, 'Invalid trophy response'); }

  Future<Map<String, dynamic>> createPs5Device({String name = 'PS5'}) async { final decoded = await _send('POST', _u('/api/activity/device'), body: {'name': name}, jsonBody: true); if (decoded is Map) return Map<String, dynamic>.from(decoded); throw ApiException(500, 'Invalid device response'); }
  Future<List<Map<String, dynamic>>> getPs5Devices() async { final decoded = await _send('GET', _u('/api/activity/device')); if (decoded is List) return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList(); throw ApiException(500, 'Invalid device list response'); }
  Future<void> deletePs5Device(String id) async { await _send('DELETE', _u('/api/activity/device?id=$id')); }
  Future<void> clearUserCaches() async { _libraryCache = null; _libraryAt = null; _becauseCache.clear(); _activityCache.clear(); _trophyListCache = null; _trophyListAt = null; _prefs ??= await SharedPreferences.getInstance(); await _prefs!.remove(_libraryDiskKey); await _prefs!.remove(_becauseDiskKey); }

  Map<String, dynamic> _snapshotFromGame(
    CatalogGame game, {
    CatalogDetails? details,
  }) => {
    'title': details?.title ?? game.title,
    'coverUrl': details?.coverUrl ?? game.coverUrl,
    'headerUrl': details?.headerUrl ?? game.headerUrl,
    'summary': details?.summary,
    'releaseDate': details?.releaseDate,
    'platforms': details?.platforms ?? game.platforms,
    'genres': details?.genres ?? <String>[],
    'metacritic': details?.metacritic ?? game.metacritic,
    'developers': details?.developers ?? <String>[],
    'publishers': details?.publishers ?? <String>[],
    'screenshots': details?.screenshots ?? <String>[],
  };

  Future<Map<String, dynamic>> linkActivityGame({
    required String platform,
    required String titleId,
    String? titleName,
    String? previousCatalogId,
    required CatalogGame game,
  }) async {
    final decoded = await _send(
      'POST',
      _u('/api/activity/link'),
      jsonBody: true,
      body: {
        'platform': platform,
        'titleId': titleId,
        'titleName': titleName,
        'previousCatalogId': previousCatalogId,
        'catalogId': game.id,
        'title': game.title,
        'coverUrl': game.coverUrl,
        'headerUrl': game.headerUrl,
      },
    );
    _activityCache.clear();
    _trophyListCache = null;
    _trophyListAt = null;
    _invalidateLibrary();
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    throw ApiException(500, 'Invalid link response');
  }

  Future<GameEntry> addToLibrary(CatalogGame game, {String status = 'playing', int? score, num? hours, bool favorite = false, String? startedAt, String? finishedAt, CatalogDetails? details}) async { final decoded = await _send('POST', _u('/api/library'), jsonBody: true, body: {'catalogId': game.id, 'status': status, 'score': score, 'hours': hours, 'favorite': favorite, 'startedAt': startedAt, 'finishedAt': finishedAt, 'snapshot': _snapshotFromGame(game, details: details)}); var entry = GameEntry.fromJson(decoded as Map<String, dynamic>); if (score != null || hours != null || favorite || startedAt != null || finishedAt != null) entry = await updateEntry(entry.id, {if (score != null) 'score': score, if (hours != null) 'hours': hours, 'favorite': favorite, if (startedAt != null) 'startedAt': startedAt, if (finishedAt != null) 'finishedAt': finishedAt}); _invalidateLibrary(); return entry; }
  Future<GameEntry> relinkLibraryEntry(
    int id,
    CatalogGame game, {
    CatalogDetails? details,
  }) async {
    final decoded = await _send(
      'POST',
      _u('/api/library/$id'),
      jsonBody: true,
      body: {
        'catalogId': game.id,
        'snapshot': _snapshotFromGame(game, details: details),
      },
    );
    _invalidateLibrary();
    _activityCache.clear();
    _trophyListCache = null;
    _trophyListAt = null;
    if (decoded is Map) {
      return GameEntry.fromJson(Map<String, dynamic>.from(decoded));
    }
    throw ApiException(500, 'Invalid entry response');
  }
  Future<GameEntry> updateEntry(int id, Map<String, dynamic> updates) async { final decoded = await _send('PATCH', _u('/api/library/$id'), jsonBody: true, body: updates); _invalidateLibrary(); return GameEntry.fromJson(decoded as Map<String, dynamic>); }
  Future<void> deleteEntry(int id) async { await _send('DELETE', _u('/api/library/$id')); _invalidateLibrary(); }
  Future<Map<String, dynamic>> exportBackup() async { final decoded = await _send('GET', _u('/api/backup')); if (decoded is Map<String, dynamic>) return decoded; throw ApiException(500, 'Invalid backup'); }
  Future<({int added, int updated})> importBackup(Object body) async { final decoded = await _send('POST', _u('/api/backup'), jsonBody: true, body: body); _invalidateLibrary(); if (decoded is! Map) throw ApiException(500, 'Invalid import'); return (added: (decoded['added'] as num?)?.toInt() ?? 0, updated: (decoded['updated'] as num?)?.toInt() ?? 0); }
  Future<bool> googleAuthEnabled() async { try { final decoded = await _send('GET', _u('/api/config')); return decoded is Map && decoded['google'] == true; } catch (_) { return false; } }
  Future<List<String>> listAvatars() async { try { final decoded = await _send('GET', _u('/api/config')); if (decoded is! Map) return const []; final raw = decoded['avatars']; if (raw is! List) return const []; return raw.map((e) => e.toString()).where((s) => s.startsWith('/avatars/avatar_')).toList(); } catch (_) { return const []; } }
  Future<({AuthUser user, String token})> signInEmail(String email, String password) async => _authPost('/api/auth/sign-in/email', {'email': email.trim(), 'password': password});
  Future<({AuthUser user, String token})> signUpEmail({required String email, required String password, required String name}) async => _authPost('/api/auth/sign-up/email', {'email': email.trim(), 'password': password, 'name': name.trim().isEmpty ? email.split('@').first : name.trim()});
  Future<({AuthUser user, String token})> _authPost(String path, Map<String, String> body) async { final uri = _u(path); final res = await _client.post(uri, headers: _headers(json: true), body: jsonEncode(body)); dynamic decoded; try { decoded = res.body.isEmpty ? null : jsonDecode(res.body); } catch (_) {} if (res.statusCode >= 400) { final msg = decoded is Map ? (decoded['message'] ?? decoded['error'] ?? 'Auth failed') : 'Auth failed (${res.statusCode})'; throw ApiException(res.statusCode, msg.toString()); } final token = _tokenFrom(decoded, res); if (token == null) throw ApiException(res.statusCode, 'Signed in but no session token'); final userMap = decoded is Map ? decoded['user'] : null; if (userMap is! Map) throw ApiException(res.statusCode, 'Signed in but no user'); return (user: AuthUser(id: userMap['id']?.toString() ?? '', email: userMap['email']?.toString() ?? '', name: userMap['name']?.toString() ?? '', image: userMap['image']?.toString()), token: token); }
  Future<AuthUser?> getSession() async { if (sessionToken == null) return null; try { final decoded = await _send('GET', _u('/api/auth/get-session')); if (decoded is Map && decoded['user'] is Map) { final u = decoded['user'] as Map; return AuthUser(id: u['id']?.toString() ?? '', email: u['email']?.toString() ?? '', name: u['name']?.toString() ?? '', image: u['image']?.toString()); } } on ApiException catch (e) { if (e.status == 401) return null; rethrow; } return null; }
  Future<void> signOut() async { try { await _send('POST', _u('/api/auth/sign-out'), jsonBody: true, body: {}); } catch (_) {} }
  Future<Map<String, dynamic>> getProfile() async { final decoded = await _send('GET', _u('/api/profile')); if (decoded is Map<String, dynamic>) return decoded; if (decoded is Map) return Map<String, dynamic>.from(decoded); throw ApiException(500, 'Invalid profile'); }
  Future<Map<String, dynamic>> updateProfile({String? name, String? image, String? banner, int? bannerY, bool clearBanner = false}) async { final decoded = await _send('PATCH', _u('/api/profile'), jsonBody: true, body: {if (name != null) 'name': name, if (image != null) 'image': image, if (clearBanner) 'banner': null, if (!clearBanner && banner != null) 'banner': banner, if (bannerY != null) 'bannerY': bannerY}); if (decoded is Map<String, dynamic>) return decoded; if (decoded is Map) return Map<String, dynamic>.from(decoded); throw ApiException(500, 'Invalid profile'); }
  Future<void> changePassword({required String currentPassword, required String newPassword}) async { await _send('POST', _u('/api/profile/password'), jsonBody: true, body: {'currentPassword': currentPassword, 'newPassword': newPassword}); }
}
