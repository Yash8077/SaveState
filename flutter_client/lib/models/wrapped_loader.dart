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

class WrappedYearSummary {
  final int year;
  final String themeId;
  final String status;
  final String topGameTitle;
  final String? coverUrl;
  final int hours;
  final bool highlighted;

  const WrappedYearSummary({
    required this.year,
    required this.themeId,
    required this.status,
    required this.topGameTitle,
    required this.coverUrl,
    required this.hours,
    required this.highlighted,
  });

  factory WrappedYearSummary.fromJson(Map<String, dynamic> json) {
    final yr = json['year'] is num ? (json['year'] as num).round() : 0;
    return WrappedYearSummary(
      year: yr,
      themeId: (json['themeId'] is String && (json['themeId'] as String).isNotEmpty)
          ? json['themeId'] as String
          : 'wrap-$yr',
      status: json['status'] == 'provisional' ? 'provisional' : 'locked',
      topGameTitle: json['topGameTitle'] is String ? json['topGameTitle'] as String : '',
      coverUrl: json['coverUrl'] is String && (json['coverUrl'] as String).trim().isNotEmpty
          ? (json['coverUrl'] as String).trim()
          : null,
      hours: json['hours'] is num ? (json['hours'] as num).round() : 0,
      highlighted: json['highlighted'] == true,
    );
  }
}

class WrappedEnvelope {
  final String status; // 'ready' | 'not_ready' | 'empty'
  final int year;
  final String themeId;
  final String? snapshotStatus;
  final String availableAt;
  final String timeZone;
  final bool highlighted;
  final int? highlightYear;
  final int? latestReadyYear;
  final int nextYear;
  final String nextAvailableAt;
  final List<WrappedYearSummary> availableYears;
  final WrappedData? data;

  const WrappedEnvelope({
    required this.status,
    required this.year,
    required this.themeId,
    this.snapshotStatus,
    required this.availableAt,
    required this.timeZone,
    required this.highlighted,
    this.highlightYear,
    this.latestReadyYear,
    required this.nextYear,
    required this.nextAvailableAt,
    required this.availableYears,
    required this.data,
  });

  factory WrappedEnvelope.fromJson(Map<String, dynamic> json) {
    // Backwards compatibility if an older server returns bare WrappedData.
    if (!json.containsKey('status') ||
        (json.containsKey('totals') && !json.containsKey('data'))) {
      final parsed = WrappedData.fromJson(json);
      return WrappedEnvelope(
        status: 'ready',
        year: parsed.year,
        themeId: parsed.themeId ?? 'wrap-${parsed.year}',
        snapshotStatus: parsed.status,
        availableAt: parsed.availableAt ?? '${parsed.year + 1}-01-01',
        timeZone: 'Asia/Kolkata',
        highlighted: false,
        highlightYear: null,
        latestReadyYear: parsed.year,
        nextYear: parsed.year + 1,
        nextAvailableAt: '${parsed.year + 2}-01-01',
        availableYears: const [],
        data: parsed,
      );
    }

    final rawYears = json['availableYears'];
    final years = rawYears is List
        ? rawYears
            .whereType<Map>()
            .map((m) => WrappedYearSummary.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : const <WrappedYearSummary>[];
    final yr = json['year'] is num ? (json['year'] as num).round() : DateTime.now().year;
    final statusRaw = json['status'];
    final status = statusRaw == 'ready' || statusRaw == 'not_ready' || statusRaw == 'empty'
        ? statusRaw as String
        : 'empty';
    final rawData = json['data'];
    return WrappedEnvelope(
      status: status,
      year: yr,
      themeId: (json['themeId'] is String && (json['themeId'] as String).isNotEmpty)
          ? json['themeId'] as String
          : 'wrap-$yr',
      snapshotStatus: json['snapshotStatus'] == 'provisional' ||
              json['snapshotStatus'] == 'locked'
          ? json['snapshotStatus'] as String
          : null,
      availableAt: json['availableAt'] is String
          ? json['availableAt'] as String
          : '${yr + 1}-01-01',
      timeZone: json['timeZone'] is String ? json['timeZone'] as String : 'Asia/Kolkata',
      highlighted: json['highlighted'] == true,
      highlightYear: json['highlightYear'] is num
          ? (json['highlightYear'] as num).round()
          : null,
      latestReadyYear: json['latestReadyYear'] is num
          ? (json['latestReadyYear'] as num).round()
          : null,
      nextYear: json['nextYear'] is num ? (json['nextYear'] as num).round() : yr,
      nextAvailableAt: json['nextAvailableAt'] is String
          ? json['nextAvailableAt'] as String
          : '${yr + 1}-01-01',
      availableYears: years,
      data: rawData is Map
          ? WrappedData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

/// Resolves a local timezone string; falls back to IST (`Asia/Kolkata`).
String localWrappedTimeZone() {
  final tzName = DateTime.now().timeZoneName;
  if (tzName == 'IST') return 'Asia/Kolkata';
  return 'Asia/Kolkata';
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
      themeId: parsed.themeId ?? 'wrap-${parsed.year}',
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
  return WrappedData(
    schema: parsed.schema,
    year: parsed.year,
    themeId: parsed.themeId ?? 'wrap-${parsed.year}',
    status: parsed.status,
    availableAt: parsed.availableAt,
    profile: parsed.profile,
    totals: parsed.totals,
    topGames: parsed.topGames,
    mosaicGames: parsed.mosaicGames,
    genres: parsed.genres,
    rhythm: parsed.rhythm,
    months: parsed.months,
    hallOfFame: parsed.hallOfFame,
    trophies: parsed.trophies,
    yearTheme: parsed.yearTheme,
  );
}

Future<WrappedEnvelope> loadWrappedEnvelope({
  required ApiClient api,
  WrappedFixtureVariant? variant,
  int? year,
}) async {
  final effective = !kDebugMode
      ? WrappedFixtureVariant.live
      : (variant ?? WrappedFixtureVariant.live);
  if (effective == WrappedFixtureVariant.live) {
    final json = await api.getWrapped(year: year, tz: localWrappedTimeZone());
    return WrappedEnvelope.fromJson(json);
  }
  final fixture = await loadWrappedFixture(effective);
  return WrappedEnvelope(
    status: fixture.isEmpty ? 'empty' : 'ready',
    year: fixture.year,
    themeId: fixture.themeId ?? 'wrap-${fixture.year}',
    snapshotStatus: fixture.status,
    availableAt: fixture.availableAt ?? '${fixture.year + 1}-01-01',
    timeZone: localWrappedTimeZone(),
    highlighted: false,
    latestReadyYear: fixture.isEmpty ? null : fixture.year,
    nextYear: fixture.year,
    nextAvailableAt: '${fixture.year + 1}-01-01',
    availableYears: const [],
    data: fixture.isEmpty ? null : fixture,
  );
}

Future<WrappedData> loadWrappedLiveOrFixture({
  required ApiClient api,
  WrappedFixtureVariant? variant,
  int year = 2026,
}) async {
  final env = await loadWrappedEnvelope(api: api, variant: variant, year: year);
  if (env.data == null) {
    throw StateError(
      env.status == 'not_ready'
          ? 'Your ${env.year} Wrapped arrives ${env.availableAt}'
          : 'No Wrap-Up data for ${env.year}.',
    );
  }
  return env.data!;
}
