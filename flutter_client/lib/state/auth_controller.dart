import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_client.dart';

typedef TokenReader = Future<String?> Function(String key);
typedef TokenWriter = Future<void> Function(String key, String value);
typedef TokenDeleter = Future<void> Function(String key);
typedef PrefsLoader = Future<SharedPreferences> Function();

class AuthController extends ChangeNotifier {
  AuthController(
    this.api, {
    TokenReader? readToken,
    TokenWriter? writeToken,
    TokenDeleter? deleteToken,
    PrefsLoader? loadPrefs,
    Duration storageTimeout = const Duration(seconds: 4),
  })  : _readToken = readToken ?? ((key) => _storage.read(key: key)),
        _writeToken =
            writeToken ?? ((key, value) => _storage.write(key: key, value: value)),
        _deleteToken = deleteToken ?? ((key) => _storage.delete(key: key)),
        _loadPrefs = loadPrefs ?? SharedPreferences.getInstance,
        _storageTimeout = storageTimeout;

  final ApiClient api;
  final TokenReader _readToken;
  final TokenWriter _writeToken;
  final TokenDeleter _deleteToken;
  final PrefsLoader _loadPrefs;
  final Duration _storageTimeout;
  static const _storage = FlutterSecureStorage();
  static const _key = 'savestate.session';
  static const _userKey = 'savestate.user_v1';

  AuthUser? user;
  bool ready = false;
  String? error;

  bool get isSignedIn => user != null;

  Future<SharedPreferences?> _safePrefs() async {
    try {
      return await _loadPrefs().timeout(_storageTimeout);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _safeReadToken() async {
    try {
      return await _readToken(_key).timeout(_storageTimeout);
    } catch (_) {
      await _safeDeleteToken();
      return null;
    }
  }

  Future<void> _safeWriteToken(String value) async {
    try {
      await _writeToken(_key, value).timeout(_storageTimeout);
    } catch (_) {}
  }

  Future<void> _safeDeleteToken() async {
    try {
      await _deleteToken(_key).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  Future<void> load() async {
    SharedPreferences? prefs;
    String? token;
    try {
      final results = await Future.wait<Object?>([
        _safePrefs(),
        _safeReadToken(),
      ]);
      prefs = results[0] as SharedPreferences?;
      token = results[1] as String?;
      api.sessionToken = token;
      if (token != null && token.isNotEmpty) {
        final cached = prefs?.getString(_userKey);
        if (cached != null) {
          try {
            final decoded = jsonDecode(cached);
            if (decoded is Map) {
              user = AuthUser.fromJson(Map<String, dynamic>.from(decoded));
            }
          } catch (_) {}
        }
      } else {
        user = null;
        api.sessionToken = null;
        try {
          await prefs?.remove(_userKey);
        } catch (_) {}
      }
    } catch (_) {
      token = null;
      user = null;
      api.sessionToken = null;
    } finally {
      ready = true;
      notifyListeners();
    }
    if (token == null || token.isEmpty) return;
    try {
      final next = await api.getSession();
      if (next == null) {
        user = null;
        api.sessionToken = null;
        await _safeDeleteToken();
        try {
          await prefs?.remove(_userKey);
        } catch (_) {}
      } else {
        user = next;
        try {
          await prefs?.setString(_userKey, jsonEncode(next.toJson()));
        } catch (_) {}
      }
    } catch (_) {
      /* keep the cached user so Home can still load the library */
    }
    notifyListeners();
  }

  Future<void> signInGoogle() async {
    error = null;
    notifyListeners();
    final result = await FlutterWebAuth2.authenticate(
      url: '${ApiClient.origin}/api/google/start',
      callbackUrlScheme: 'savestate',
    );
    final token = Uri.parse(result).queryParameters['token'];
    if (token == null || token.isEmpty) {
      throw ApiException(401, 'Google sign-in did not return a session');
    }
    api.sessionToken = token;
    final user = await api.getSession();
    if (user == null) {
      api.sessionToken = null;
      throw ApiException(401, 'Google sign-in session was invalid');
    }
    await _setSession(token, user);
  }

  Future<void> signIn(String email, String password) async {
    error = null;
    notifyListeners();
    final result = await api.signInEmail(email, password);
    await _setSession(result.token, result.user);
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    error = null;
    notifyListeners();
    final result =
        await api.signUpEmail(email: email, password: password, name: name);
    await _setSession(result.token, result.user);
  }

  Future<void> signOut() async {
    await api.signOut();
    api.sessionToken = null;
    user = null;
    await _safeDeleteToken();
    final prefs = await _safePrefs();
    try {
      await prefs?.remove(_userKey);
    } catch (_) {}
    try {
      await api.clearUserCaches();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _setSession(String token, AuthUser next) async {
    api.sessionToken = token;
    user = next;
    await _safeWriteToken(token);
    final prefs = await _safePrefs();
    try {
      await prefs?.setString(_userKey, jsonEncode(next.toJson()));
    } catch (_) {}
    notifyListeners();
  }

  Future<void> applyProfile({required String name, String? image}) async {
    if (user == null) return;
    user = AuthUser(
      id: user!.id,
      email: user!.email,
      name: name,
      image: image,
    );
    final prefs = await _safePrefs();
    try {
      await prefs?.setString(_userKey, jsonEncode(user!.toJson()));
    } catch (_) {}
    notifyListeners();
  }
}
