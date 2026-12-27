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
  final String status; // 'so_far' | 'provisional' | 'locked'
  final String title;
  final String topGameTitle;
  final String? coverUrl;
  final int hours;
  final bool showOnStats;

  const WrappedYearSummary({
    required this.year,
    required this.themeId,
    required this.status,
    required this.title,
    required this.topGameTitle,
    required this.coverUrl,
    required this.hours,
    required this.showOnStats,
  });

  factory WrappedYearSummary.fromJson(Map<String, dynamic> json) {
    final yr = json['year'] is num ? (json['year'] as num).round() : 0;
    final rawStatus = json['status'];
    final st = rawStatus == 'so_far' ||
            rawStatus == 'provisional' ||
            rawStatus == 'locked'
        ? rawStatus as String
        : 'locked';
    return WrappedYearSummary(
      year: yr,
      themeId:
          (json['themeId'] is String && (json['themeId'] as String).isNotEmpty)
              ? json['themeId'] as String
              : 'wrap-$yr',
      status: st,
      title: json['title'] is String && (json['title'] as String).isNotEmpty
          ? json['title'] as String
          : (st == 'so_far' ? '$yr so far' : 'Your $yr Wrapped'),
      topGameTitle:
          json['topGameTitle'] is String ? json['topGameTitle'] as String : '',
      coverUrl: json['coverUrl'] is String &&
              (json['coverUrl'] as String).trim().isNotEmpty
          ? (json['coverUrl'] as String).trim()
          : null,
      hours: json['hours'] is num ? (json['hours'] as num).round() : 0,
      showOnStats: json['showOnStats'] == true,
    );
  }
}

class WrappedEnvelope {
  final String status; // 'not_ready' | 'so_far' | 'provisional' | 'locked' | 'empty'
  final int year;
  final String? title;
  final String themeId;
  final String? snapshotStatus;
  final String availableAt;
  final String timeZone;
  final bool showOnStats;
  final int? statsYear;
  final String nextAvailableLabel;
  final List<WrappedYearSummary> availableYears;
  final WrappedData? data;

  const WrappedEnvelope({
    required this.status,
    required this.year,
    this.title,
    required this.themeId,
    this.snapshotStatus,
    required this.availableAt,
    required this.timeZone,
    required this.showOnStats,
    this.statsYear,
    required this.nextAvailableLabel,
    required this.availableYears,
    required this.data,
  });

  factory WrappedEnvelope.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('status') ||
        (json.containsKey('totals') && !json.containsKey('data'))) {
      final parsed = WrappedData.fromJson(json);
      return WrappedEnvelope(
        status: 'locked',
        year: parsed.year,
        title: parsed.title ?? 'Your ${parsed.year} Wrapped',
        themeId: parsed.themeId ?? 'wrap-${parsed.year}',
        snapshotStatus: 'locked',
        availableAt: parsed.availableAt ?? '${parsed.year}-12-15',
        timeZone: 'Asia/Kolkata',
        showOnStats: false,
        statsYear: null,
        nextAvailableLabel: 'Arrives 15 December',
        availableYears: const [],
        data: parsed,
      );
    }

    final rawYears = json['availableYears'];
    final years = rawYears is List
        ? rawYears
            .whereType<Map>()
            .map((m) =>
                WrappedYearSummary.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : const <WrappedYearSummary>[];
    final yr =
        json['year'] is num ? (json['year'] as num).round() : DateTime.now().year;
    final statusRaw = json['status'];
    final status = statusRaw == 'not_ready' ||
            statusRaw == 'so_far' ||
            statusRaw == 'provisional' ||
            statusRaw == 'locked' ||
            statusRaw == 'empty'
        ? statusRaw as String
        : 'empty';
    final rawData = json['data'];
    return WrappedEnvelope(
      status: status,
      year: yr,
      title: json['title'] is String && (json['title'] as String).trim().isNotEmpty
          ? (json['title'] as String).trim()
          : null,
      themeId:
          (json['themeId'] is String && (json['themeId'] as String).isNotEmpty)
              ? json['themeId'] as String
              : 'wrap-$yr',
      snapshotStatus: json['snapshotStatus'] == 'provisional' ||
              json['snapshotStatus'] == 'locked'
          ? json['snapshotStatus'] as String
          : null,
      availableAt: json['availableAt'] is String
          ? json['availableAt'] as String
          : '$yr-12-15',
      timeZone:
          json['timeZone'] is String ? json['timeZone'] as String : 'Asia/Kolkata',
      showOnStats: json['showOnStats'] == true,
      statsYear:
          json['statsYear'] is num ? (json['statsYear'] as num).round() : null,
      nextAvailableLabel: json['nextAvailableLabel'] is String
          ? json['nextAvailableLabel'] as String
          : 'Arrives 15 December',
      availableYears: years,
      data: rawData is Map
          ? WrappedData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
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
      title: parsed.title,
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
    title: parsed.title ?? 'Your ${parsed.year} Wrapped',
    status: parsed.status ?? 'so_far',
    availableAt: parsed.availableAt ?? '${parsed.year}-12-15',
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
    final json = await api.getWrapped(year: year);
    return WrappedEnvelope.fromJson(json);
  }
  final fixture = await loadWrappedFixture(effective);
  return WrappedEnvelope(
    status: fixture.isEmpty ? 'empty' : 'so_far',
    year: fixture.year,
    title: fixture.isEmpty ? null : '${fixture.year} so far',
    themeId: fixture.themeId ?? 'wrap-${fixture.year}',
    snapshotStatus: fixture.isEmpty ? null : 'provisional',
    availableAt: fixture.availableAt ?? '${fixture.year}-12-15',
    timeZone: 'Asia/Kolkata',
    showOnStats: !fixture.isEmpty,
    statsYear: fixture.isEmpty ? null : fixture.year,
    nextAvailableLabel: 'Arrives 15 December',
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
          ? 'Arrives 15 December'
          : 'No Wrap-Up data for ${env.year}.',
    );
  }
  return env.data!;
}
