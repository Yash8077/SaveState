import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/api_client.dart';
import 'wrapped_demo.dart';

enum WrappedFixtureVariant {
  real2026,
  trophiesPreview,
  empty,
  error,
  live,
}

Future<WrappedData> loadWrappedFixture([
  WrappedFixtureVariant variant = WrappedFixtureVariant.real2026,
]) async {
  if (variant == WrappedFixtureVariant.error) {
    throw StateError('Simulated Wrapped data load failure');
  }
  final path = variant == WrappedFixtureVariant.trophiesPreview
      ? 'assets/wrapped/fixture-2026-trophies-preview.json'
      : 'assets/wrapped/fixture-2026.json';
  final raw = await rootBundle.loadString(path);
  final parsed = WrappedData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  if (variant == WrappedFixtureVariant.empty) {
    return WrappedData(
      schema: parsed.schema,
      year: parsed.year,
      profile: parsed.profile,
      totals: const WrappedTotals(
        hours: 0,
        gamesPlayed: 0,
        newGamesTried: 0,
        avgHoursPerActiveDay: 0,
      ),
      topGames: const [],
      genres: parsed.genres,
      rhythm: parsed.rhythm,
      months: parsed.months,
      hallOfFame: const [],
      trophies: null,
      yearTheme: parsed.yearTheme,
    );
  }
  return parsed;
}

Future<WrappedData> loadWrappedLiveOrFixture({
  required ApiClient api,
  WrappedFixtureVariant? variant,
  int year = 2026,
}) async {
  final effective = !kDebugMode
      ? WrappedFixtureVariant.live
      : (variant ?? WrappedFixtureVariant.real2026);
  if (effective == WrappedFixtureVariant.live) {
    final json = await api.getWrapped(year: year);
    return WrappedData.fromJson(json);
  }
  return loadWrappedFixture(effective);
}
