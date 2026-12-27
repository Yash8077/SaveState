import 'package:flutter/services.dart';

/// Switches the Android launcher `<activity-alias>` via `MainActivity.kt`.
/// No-ops gracefully on non-Android platforms or if the native channel is
/// unavailable (e.g. unit tests or older APKs).
class AppIconService {
  static const _channel = MethodChannel('savestate/app_icon');

  static Future<bool> setIcon(String iconId) async {
    try {
      final ok = await _channel.invokeMethod<bool>('setIcon', {'id': iconId});
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<String?> getIcon() async {
    try {
      return await _channel.invokeMethod<String>('getIcon');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
