import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_icon_service.dart';

enum AppThemeMode { system, light, dark }

enum WrappedColorMode { year, dynamic, classic }

enum AppIconId {
  flagships(
    'flagships',
    'Flagships',
    'GoW · Spider-Man · Yōtei · Astro',
  ),
  legends(
    'legends',
    'Story Legends',
    'Tsushima · Horizon · TLOU · Uncharted',
  ),
  scifi(
    'scifi',
    'Sci-Fi & Speed',
    'Ratchet · Helldivers · GT · Returnal',
  ),
  moody(
    'moody',
    'Moody Icons',
    'Bloodborne · Death Stranding · Ω · Yōtei',
  ),
  heritage(
    'heritage',
    'Heritage',
    'Spider-Man · Horizon · Sly · Astro',
  );

  const AppIconId(this.key, this.label, this.games);
  final String key;
  final String label;
  final String games;

  String get assetPath => 'assets/brand/$key.png';

  static AppIconId fromKey(String? raw) {
    for (final item in AppIconId.values) {
      if (item.key == raw) return item;
    }
    return AppIconId.flagships;
  }
}

class ThemeController extends ChangeNotifier {
  static const _modeKey = 'theme_mode';
  static const _modeV2Key = 'theme_mode_v2';
  static const _dynamicKey = 'dynamic_color';
  static const _perGameColorKey = 'per_game_dynamic_color';
  static const _accentKey = 'accent_index';
  static const _oledKey = 'oled';
  static const _wrappedColorKey = 'wrapped_color_mode';
  static const _appIconKey = 'app_icon_id';

  static const accents = <Color>[
    Color(0xFF4FD8C4),
    Color(0xFF8EC8FF),
    Color(0xFFD0BCFF),
    Color(0xFFE4C18A),
    Color(0xFFFFB4AB),
  ];

  static const accentLabels = <String>[
    'Teal',
    'Blue',
    'Violet',
    'Amber',
    'Rose',
  ];

  AppThemeMode mode = AppThemeMode.dark;
  bool useDynamicColor = true;
  bool perGameDynamicColor = true;
  bool oled = false;
  int accentIndex = 0;
  WrappedColorMode wrappedColorMode = WrappedColorMode.year;
  AppIconId appIconId = AppIconId.flagships;

  Color get accent =>
      accents[accentIndex.clamp(0, accents.length - 1)];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(_modeKey) ?? 2;
    if (prefs.getBool(_modeV2Key) == true) {
      mode = AppThemeMode.values[stored.clamp(0, AppThemeMode.values.length - 1)];
      oled = prefs.getBool(_oledKey) ?? false;
    } else {
      if (stored == 0) {
        mode = AppThemeMode.system;
      } else {
        mode = AppThemeMode.dark;
        oled = stored == 2;
      }
      await prefs.setBool(_modeV2Key, true);
      await prefs.setInt(_modeKey, mode.index);
      await prefs.setBool(_oledKey, oled);
    }
    useDynamicColor = prefs.getBool(_dynamicKey) ?? true;
    perGameDynamicColor = prefs.getBool(_perGameColorKey) ?? true;
    accentIndex = (prefs.getInt(_accentKey) ?? 0).clamp(0, accents.length - 1);
    final rawWrapped = prefs.getString(_wrappedColorKey);
    wrappedColorMode = switch (rawWrapped) {
      'classic' => WrappedColorMode.classic,
      'dynamic' => WrappedColorMode.dynamic,
      _ => WrappedColorMode.year,
    };
    appIconId = AppIconId.fromKey(prefs.getString(_appIconKey));
    notifyListeners();
    final nativeIcon = await AppIconService.getIcon();
    if (nativeIcon != null) {
      final parsed = AppIconId.fromKey(nativeIcon);
      if (parsed != appIconId) {
        appIconId = parsed;
        await prefs.setString(_appIconKey, parsed.key);
        notifyListeners();
      }
    }
  }

  Future<void> setMode(AppThemeMode value) async {
    mode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_modeKey, value.index);
    await prefs.setBool(_modeV2Key, true);
    notifyListeners();
  }

  Future<void> setDynamicColor(bool value) async {
    useDynamicColor = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dynamicKey, value);
    notifyListeners();
  }

  Future<void> setPerGameDynamicColor(bool value) async {
    perGameDynamicColor = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_perGameColorKey, value);
    notifyListeners();
  }

  Future<void> setOled(bool value) async {
    oled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_oledKey, value);
    notifyListeners();
  }

  Future<void> setAccentIndex(int value) async {
    accentIndex = value.clamp(0, accents.length - 1);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, accentIndex);
    notifyListeners();
  }

  Future<void> setWrappedColorMode(WrappedColorMode value) async {
    wrappedColorMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_wrappedColorKey, value.name);
    notifyListeners();
  }

  Future<bool> setAppIcon(AppIconId value) async {
    appIconId = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appIconKey, value.key);
    notifyListeners();
    return AppIconService.setIcon(value.key);
  }

  ThemeMode get materialThemeMode {
    switch (mode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  ColorScheme darkScheme(ColorScheme? dynamicScheme) {
    final base = (useDynamicColor && dynamicScheme != null)
        ? dynamicScheme
        : ColorScheme.fromSeed(
            seedColor: accent,
            brightness: Brightness.dark,
          );
    if (!oled) return base;
    return base.copyWith(
      surface: Colors.black,
      surfaceContainer: const Color(0xFF0C1012),
      surfaceContainerLow: const Color(0xFF0A0A0A),
      surfaceContainerHigh: const Color(0xFF151B1D),
      surfaceContainerHighest: const Color(0xFF1A2224),
    );
  }

  ColorScheme lightScheme(ColorScheme? dynamicScheme) {
    if (useDynamicColor && dynamicScheme != null) return dynamicScheme;
    return ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.light,
    );
  }
}
