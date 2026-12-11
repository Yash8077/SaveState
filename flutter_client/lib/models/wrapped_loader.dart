import 'dart:convert';

import 'package:flutter/services.dart';

import 'wrapped_demo.dart';

enum WrappedFixtureVariant { withTrophies, noTrophies, empty, error }

Future<WrappedData> loadWrappedFixture([
  WrappedFixtureVariant variant = WrappedFixtureVariant.withTrophies,
]) async {
  if (variant == WrappedFixtureVariant.error) {
    throw StateError('Simulated Wrapped data load failure');
  }
  final path = variant == WrappedFixtureVariant.noTrophies ||
          variant == WrappedFixtureVariant.empty
      ? 'assets/wrapped/fixture-2026-no-trophies.json'
      : 'assets/wrapped/fixture-2026.json';
  final raw = await rootBundle.loadString(path);
  final parsed = WrappedData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  if (variant == WrappedFixtureVariant.empty) {
    return WrappedData(
      schema: parsed.schema,
      year: parsed.year,
      profile: parsed.profile,
      totals: const WrappedTotals(hours: 0, gamesPlayed: 0, newGamesTried: 0),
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
