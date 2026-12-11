import 'dart:convert';

import 'package:flutter/services.dart';

class WrappedTrophyCounts {
  final int total;
  final int platinum;
  final int gold;
  final int silver;
  final int bronze;

  const WrappedTrophyCounts({
    required this.total,
    required this.platinum,
    required this.gold,
    required this.silver,
    required this.bronze,
  });

  factory WrappedTrophyCounts.fromJson(Map<String, dynamic> json) {
    return WrappedTrophyCounts(
      total: _asInt(json['total']),
      platinum: _asInt(json['platinum']),
      gold: _asInt(json['gold']),
      silver: _asInt(json['silver']),
      bronze: _asInt(json['bronze']),
    );
  }
}

class WrappedTopGame {
  final int rank;
  final String title;
  final int hours;
  final int pctOfTotal;
  final int sessions;
  final String? coverUrl;
  final int? trophies;

  const WrappedTopGame({
    required this.rank,
    required this.title,
    required this.hours,
    required this.pctOfTotal,
    required this.sessions,
    required this.coverUrl,
    required this.trophies,
  });

  factory WrappedTopGame.fromJson(Map<String, dynamic> json, int fallbackRank) {
    return WrappedTopGame(
      rank: _asInt(json['rank'], fallbackRank),
      title: _asStr(json['title']),
      hours: _asInt(json['hours']),
      pctOfTotal: _asInt(json['pctOfTotal']),
      sessions: _asInt(json['sessions']),
      coverUrl: _asNullableUrl(json['coverUrl']),
      trophies: json['trophies'] is num ? (json['trophies'] as num).round() : null,
    );
  }
}

class WrappedGenre {
  final String name;
  final int pct;

  const WrappedGenre({required this.name, required this.pct});

  factory WrappedGenre.fromJson(Map<String, dynamic> json) {
    return WrappedGenre(
      name: _asStr(json['name']),
      pct: _asInt(json['pct']),
    );
  }
}

class WrappedBiggestDay {
  final String date;
  final int hours;
  final String game;

  const WrappedBiggestDay({
    required this.date,
    required this.hours,
    required this.game,
  });

  factory WrappedBiggestDay.fromJson(Map<String, dynamic> json) {
    return WrappedBiggestDay(
      date: _asStr(json['date']),
      hours: _asInt(json['hours']),
      game: _asStr(json['game']),
    );
  }
}

class WrappedMostReturned {
  final String title;
  final int daysPlayed;

  const WrappedMostReturned({required this.title, required this.daysPlayed});

  factory WrappedMostReturned.fromJson(Map<String, dynamic> json) {
    return WrappedMostReturned(
      title: _asStr(json['title']),
      daysPlayed: _asInt(json['daysPlayed']),
    );
  }
}

class WrappedRhythm {
  final int daysPlayed;
  final int longestStreak;
  final List<int> weekdayHours;
  final WrappedBiggestDay biggestDay;
  final WrappedMostReturned mostReturnedGame;

  const WrappedRhythm({
    required this.daysPlayed,
    required this.longestStreak,
    required this.weekdayHours,
    required this.biggestDay,
    required this.mostReturnedGame,
  });

  factory WrappedRhythm.fromJson(Map<String, dynamic> json) {
    final rawDays = json['weekdayHours'];
    final days = List<int>.generate(
      7,
      (i) => rawDays is List && i < rawDays.length ? _asInt(rawDays[i]) : 0,
    );
    return WrappedRhythm(
      daysPlayed: _asInt(json['daysPlayed']),
      longestStreak: _asInt(json['longestStreak']),
      weekdayHours: days,
      biggestDay: WrappedBiggestDay.fromJson(_asMap(json['biggestDay'])),
      mostReturnedGame: WrappedMostReturned.fromJson(
        _asMap(json['mostReturnedGame']),
      ),
    );
  }
}

class WrappedMonthTopGame {
  final String title;
  final int hours;
  final String? coverUrl;

  const WrappedMonthTopGame({
    required this.title,
    required this.hours,
    required this.coverUrl,
  });

  factory WrappedMonthTopGame.fromJson(Map<String, dynamic> json) {
    return WrappedMonthTopGame(
      title: _asStr(json['title']),
      hours: _asInt(json['hours']),
      coverUrl: _asNullableUrl(json['coverUrl']),
    );
  }
}

class WrappedMonthSummary {
  final int month;
  final int hours;
  final int gamesPlayed;
  final WrappedMonthTopGame topGame;
  final WrappedTrophyCounts? trophies;

  const WrappedMonthSummary({
    required this.month,
    required this.hours,
    required this.gamesPlayed,
    required this.topGame,
    required this.trophies,
  });

  factory WrappedMonthSummary.fromJson(
    Map<String, dynamic> json,
    int fallbackMonth,
  ) {
    final rawT = json['trophies'];
    return WrappedMonthSummary(
      month: _asInt(json['month'], fallbackMonth),
      hours: _asInt(json['hours']),
      gamesPlayed: _asInt(json['gamesPlayed']),
      topGame: WrappedMonthTopGame.fromJson(_asMap(json['topGame'])),
      trophies: rawT is Map<String, dynamic>
          ? WrappedTrophyCounts.fromJson(rawT)
          : null,
    );
  }
}

class WrappedHallEntry {
  final int year;
  final String title;
  final String? coverUrl;

  const WrappedHallEntry({
    required this.year,
    required this.title,
    required this.coverUrl,
  });

  factory WrappedHallEntry.fromJson(Map<String, dynamic> json) {
    return WrappedHallEntry(
      year: _asInt(json['year']),
      title: _asStr(json['title']),
      coverUrl: _asNullableUrl(json['coverUrl']),
    );
  }
}

class WrappedMilestone {
  final int num;
  final String date;
  final String game;
  final String tier;
  final String title;
  final String desc;

  const WrappedMilestone({
    required this.num,
    required this.date,
    required this.game,
    required this.tier,
    required this.title,
    required this.desc,
  });

  factory WrappedMilestone.fromJson(Map<String, dynamic> json) {
    return WrappedMilestone(
      num: _asInt(json['num']),
      date: _asStr(json['date']),
      game: _asStr(json['game']),
      tier: _asStr(json['tier'], 'bronze'),
      title: _asStr(json['title']),
      desc: _asStr(json['desc']),
    );
  }
}

class WrappedTrophiesData {
  final bool available;
  final int total;
  final int level;
  final int growthPct;
  final int platinum;
  final int gold;
  final int silver;
  final int bronze;
  final List<WrappedMilestone> milestones;
  final int milestoneCount;
  final String biggestHaulGame;

  const WrappedTrophiesData({
    required this.available,
    required this.total,
    required this.level,
    required this.growthPct,
    required this.platinum,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.milestones,
    required this.milestoneCount,
    required this.biggestHaulGame,
  });

  factory WrappedTrophiesData.fromJson(Map<String, dynamic> json) {
    final tiers = _asMap(json['tiers']);
    final rawMs = json['milestones'];
    return WrappedTrophiesData(
      available: json['available'] == true,
      total: _asInt(json['total']),
      level: _asInt(json['level']),
      growthPct: _asInt(json['growthPct']),
      platinum: _asInt(tiers['platinum']),
      gold: _asInt(tiers['gold']),
      silver: _asInt(tiers['silver']),
      bronze: _asInt(tiers['bronze']),
      milestones: rawMs is List
          ? rawMs
              .whereType<Map<String, dynamic>>()
              .map(WrappedMilestone.fromJson)
              .toList()
          : const [],
      milestoneCount: _asInt(json['milestoneCount']),
      biggestHaulGame: _asStr(json['biggestHaulGame']),
    );
  }
}

class WrappedYearTheme {
  final String word;
  final int glitchPattern;
  final List<int> accentOrder;

  const WrappedYearTheme({
    required this.word,
    required this.glitchPattern,
    required this.accentOrder,
  });

  factory WrappedYearTheme.fromJson(Map<String, dynamic> json) {
    final gp = _asInt(json['glitchPattern']);
    final rawOrder = json['accentOrder'];
    return WrappedYearTheme(
      word: _asStr(json['word'], 'WRAP-UP'),
      glitchPattern: (gp == 1 || gp == 2) ? gp : 0,
      accentOrder: List<int>.generate(
        3,
        (i) => rawOrder is List && i < rawOrder.length ? _asInt(rawOrder[i], i) : i,
      ),
    );
  }
}

class WrappedProfile {
  final String name;
  final int? joinedYear;
  final String avatarAsset;

  const WrappedProfile({
    required this.name,
    required this.joinedYear,
    required this.avatarAsset,
  });

  factory WrappedProfile.fromJson(Map<String, dynamic> json) {
    return WrappedProfile(
      name: _asStr(json['name'], 'Player'),
      joinedYear: json['joinedYear'] is num
          ? (json['joinedYear'] as num).round()
          : null,
      avatarAsset: _asStr(json['avatarAsset'], '/avatars/avatar_6.png'),
    );
  }
}

class WrappedTotals {
  final int hours;
  final int gamesPlayed;
  final int newGamesTried;

  const WrappedTotals({
    required this.hours,
    required this.gamesPlayed,
    required this.newGamesTried,
  });

  factory WrappedTotals.fromJson(Map<String, dynamic> json) {
    return WrappedTotals(
      hours: _asInt(json['hours']),
      gamesPlayed: _asInt(json['gamesPlayed']),
      newGamesTried: _asInt(json['newGamesTried']),
    );
  }
}

class WrappedData {
  final int schema;
  final int year;
  final WrappedProfile profile;
  final WrappedTotals totals;
  final List<WrappedTopGame> topGames;
  final List<WrappedGenre> genres;
  final WrappedRhythm rhythm;
  final List<WrappedMonthSummary> months;
  final List<WrappedHallEntry> hallOfFame;
  final WrappedTrophiesData? trophies;
  final WrappedYearTheme yearTheme;

  const WrappedData({
    required this.schema,
    required this.year,
    required this.profile,
    required this.totals,
    required this.topGames,
    required this.genres,
    required this.rhythm,
    required this.months,
    required this.hallOfFame,
    required this.trophies,
    required this.yearTheme,
  });

  bool get hasTrophies => trophies != null && trophies!.available;

  bool get isEmpty =>
      totals.hours <= 0 || totals.gamesPlayed <= 0 || topGames.isEmpty;

  factory WrappedData.fromJson(Map<String, dynamic> json) {
    final topRaw = (json['topGames'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .take(5)
        .toList();
    final genresRaw = (json['genres'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .take(4)
        .toList();
    final monthsRaw = (json['months'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final hallRaw = (json['hallOfFame'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final trophiesRaw = json['trophies'];

    return WrappedData(
      schema: _asInt(json['schema'], 1),
      year: _asInt(json['year'], 2026),
      profile: WrappedProfile.fromJson(_asMap(json['profile'])),
      totals: WrappedTotals.fromJson(_asMap(json['totals'])),
      topGames: List.generate(
        topRaw.length,
        (i) => WrappedTopGame.fromJson(topRaw[i], i + 1),
      ),
      genres: genresRaw.map(WrappedGenre.fromJson).toList(),
      rhythm: WrappedRhythm.fromJson(_asMap(json['rhythm'])),
      months: List.generate(
        monthsRaw.length,
        (i) => WrappedMonthSummary.fromJson(monthsRaw[i], i + 1),
      ),
      hallOfFame: hallRaw.map(WrappedHallEntry.fromJson).toList(),
      trophies: trophiesRaw is Map<String, dynamic>
          ? WrappedTrophiesData.fromJson(trophiesRaw)
          : null,
      yearTheme: WrappedYearTheme.fromJson(_asMap(json['yearTheme'])),
    );
  }
}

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

Map<String, dynamic> _asMap(dynamic v) =>
    v is Map<String, dynamic> ? v : const {};
int _asInt(dynamic v, [int fallback = 0]) =>
    v is num ? v.round() : fallback;
String _asStr(dynamic v, [String fallback = '']) =>
    v is String ? v : fallback;
String? _asNullableUrl(dynamic v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;
