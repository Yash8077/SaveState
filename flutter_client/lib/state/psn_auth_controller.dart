import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/psn_auth.dart';
import '../services/api_client.dart';
import '../services/psn_notifications.dart';
import '../services/sync_health_api.dart';

class PsnAuthController extends ChangeNotifier {
  PsnAuthController(this.api);

  final ApiClient api;
  PsnAuthStatus status = PsnAuthStatus.unknown;
  bool hidden = true;

  Future<void> refresh() async {
    final token = api.sessionToken;
    if (token == null || token.isEmpty) {
      status = PsnAuthStatus.unknown;
      hidden = true;
      notifyListeners();
      return;
    }

    try {
      final raw = await api.getSyncStatus();
      status = PsnAuthStatus.fromJson(raw['psnAuth']);
      hidden = await _storedHidden(status);
    } catch (_) {
      hidden = await _storedHidden(status);
    }
    notifyListeners();
    unawaited(syncPsnNotifications(status));
  }

  Future<void> dismiss() async {
    final key = psnBannerDismissKey(status, DateTime.now());
    if (key == null) return;
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 4));
      await prefs.setBool(key, true);
    } catch (_) {}
    hidden = true;
    notifyListeners();
  }

  Future<bool> _storedHidden(PsnAuthStatus next) async {
    final key = psnBannerDismissKey(next, DateTime.now());
    if (key == null) return true;
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 4));
      return prefs.getBool(key) ?? false;
    } catch (_) {
      return false;
    }
  }
}
