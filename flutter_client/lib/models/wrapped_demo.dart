// Models parsed strictly from the shared fixture-2026 JSON contract.
import 'wrapped_trophy_models.dart';
export 'wrapped_trophy_models.dart';

class WrappedTopGame {
  final int rank;
  final String title;
  final int hours;
  final int pctOfTotal;
  final int? sessions;
  final String? coverUrl;
  final int? trophies;
  final String? catalogId;

  const WrappedTopGame({
    required this.rank,
    required this.title,
    required this.hours,
    required this.pctOfTotal,
    required this.sessions,
    required this.coverUrl,
    required this.trophies,
    this.catalogId,
  });

  factory WrappedTopGame.fromJson(Map<String, dynamic> json, int fallbackRank) {
    return WrappedTopGame(
      rank: _asInt(json['rank'], fallbackRank),
      title: _asStr(json['title']),
      hours: _asInt(json['hours']),
      pctOfTotal: _asInt(json['pctOfTotal']),
      sessions: json['sessions'] is num ? (json['sessions'] as num).round() : null,
      coverUrl: _asNullableUrl(json['coverUrl']),
      trophies: json['trophies'] is num ? (json['trophies'] as num).round() : null,
      catalogId: json['catalogId']?.toString(),
    );
  }
}

class WrappedGenre {
  final String name;
  final int pct;
  final String? topGameCover;

  const WrappedGenre({
    required this.name,
    required this.pct,
    this.topGameCover,
  });

  factory WrappedGenre.fromJson(Map<String, dynamic> json) {
    return WrappedGenre(
      name: _asStr(json['name']),
      pct: _asInt(json['pct']),
      topGameCover: _asNullableUrl(json['topGameCover']),
    );
  }
}

class WrappedMosaicGame {
  final String title;
  final String? coverUrl;
  final String? catalogId;

  const WrappedMosaicGame({
    required this.title,
    required this.coverUrl,
    this.catalogId,
  });

  factory WrappedMosaicGame.fromJson(Map<String, dynamic> json) {
    return WrappedMosaicGame(
      title: _asStr(json['title']),
      coverUrl: _asNullableUrl(json['coverUrl']),
      catalogId: json['catalogId']?.toString(),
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
      trophies: rawT is Map
          ? WrappedTrophyCounts.fromJson(Map<String, dynamic>.from(rawT))
          : null,
    );
  }
}

class WrappedHallEntry {
  final int year;
  final String title;
  final String? coverUrl;
  final int? hours;
  final String? themeId;

  const WrappedHallEntry({
    required this.year,
    required this.title,
    required this.coverUrl,
    this.hours,
    this.themeId,
  });

  factory WrappedHallEntry.fromJson(Map<String, dynamic> json) {
    final rawHours = json['hours'];
    final rawTheme = json['themeId'];
    return WrappedHallEntry(
      year: _asInt(json['year']),
      title: _asStr(json['title']),
      coverUrl: _asNullableUrl(json['coverUrl']),
      hours: rawHours is num ? rawHours.round() : null,
      themeId: rawTheme is String && rawTheme.trim().isNotEmpty
          ? rawTheme.trim()
          : null,
    );
  }
}

class WrappedYearTheme {
  final String? word;
  final int glitchPattern;
  final List<int> accentOrder;

  const WrappedYearTheme({
    this.word,
    required this.glitchPattern,
    required this.accentOrder,
  });

  factory WrappedYearTheme.fromJson(Map<String, dynamic> json) {
    final gp = _asInt(json['glitchPattern']);
    final rawOrder = json['accentOrder'];
    final rawWord = json['word'];
    return WrappedYearTheme(
      word: rawWord is String && rawWord.trim().isNotEmpty ? rawWord.trim() : null,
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
  final int? newGamesTried;
  final double? avgHoursPerActiveDay;

  const WrappedTotals({
    required this.hours,
    required this.gamesPlayed,
    required this.newGamesTried,
    this.avgHoursPerActiveDay,
  });

  factory WrappedTotals.fromJson(Map<String, dynamic> json) {
    final rawNew = json['newGamesTried'];
    final rawAvg = json['avgHoursPerActiveDay'];
    return WrappedTotals(
      hours: _asInt(json['hours']),
      gamesPlayed: _asInt(json['gamesPlayed']),
      newGamesTried: rawNew is num ? rawNew.round() : null,
      avgHoursPerActiveDay: rawAvg is num ? rawAvg.toDouble() : null,
    );
  }
}

class WrappedData {
  final int schema;
  final int year;
  final String? themeId;
  final String? title;
  final String? status;
  final String? availableAt;
  final WrappedProfile profile;
  final WrappedTotals totals;
  final List<WrappedTopGame> topGames;
  final List<WrappedMosaicGame> mosaicGames;
  final List<WrappedGenre> genres;
  final WrappedRhythm rhythm;
  final List<WrappedMonthSummary> months;
  final List<WrappedHallEntry> hallOfFame;
  final WrappedTrophiesData? trophies;
  final WrappedYearTheme yearTheme;

  const WrappedData({
    required this.schema,
    required this.year,
    this.themeId,
    this.title,
    this.status,
    this.availableAt,
    required this.profile,
    required this.totals,
    required this.topGames,
    this.mosaicGames = const [],
    required this.genres,
    required this.rhythm,
    required this.months,
    required this.hallOfFame,
    required this.trophies,
    required this.yearTheme,
  });

  bool get hasTrophies =>
      trophies != null && trophies!.available && trophies!.hasEarnDates;

  bool get isEmpty =>
      totals.hours <= 0 || totals.gamesPlayed <= 0 || topGames.isEmpty;

  factory WrappedData.fromJson(Map<String, dynamic> json) {
    final topRaw = _asMapList(json['topGames']).take(5).toList();
    final mosaicRaw = _asMapList(json['mosaicGames']).take(15).toList();
    final genresRaw = _asMapList(json['genres']).take(4).toList();
    final monthsRaw = _asMapList(json['months']);
    final hallRaw = _asMapList(json['hallOfFame']);
    final trophiesRaw = json['trophies'];

    final rawThemeId = json['themeId'];
    final rawTitle = json['title'];
    final rawStatus = json['status'];
    final rawAvailable = json['availableAt'];
    return WrappedData(
      schema: _asInt(json['schema'], 1),
      year: _asInt(json['year'], 2026),
      themeId: rawThemeId is String && rawThemeId.trim().isNotEmpty
          ? rawThemeId.trim()
          : null,
      title: rawTitle is String && rawTitle.trim().isNotEmpty
          ? rawTitle.trim()
          : null,
      status: rawStatus == 'so_far' ||
              rawStatus == 'provisional' ||
              rawStatus == 'locked'
          ? rawStatus as String
          : null,
      availableAt: rawAvailable is String && rawAvailable.trim().isNotEmpty
          ? rawAvailable.trim()
          : null,
      profile: WrappedProfile.fromJson(_asMap(json['profile'])),
      totals: WrappedTotals.fromJson(_asMap(json['totals'])),
      topGames: List.generate(
        topRaw.length,
        (i) => WrappedTopGame.fromJson(topRaw[i], i + 1),
      ),
      mosaicGames: mosaicRaw.map(WrappedMosaicGame.fromJson).toList(),
      genres: genresRaw.map(WrappedGenre.fromJson).toList(),
      rhythm: WrappedRhythm.fromJson(_asMap(json['rhythm'])),
      months: List.generate(
        monthsRaw.length,
        (i) => WrappedMonthSummary.fromJson(monthsRaw[i], i + 1),
      ),
      hallOfFame: hallRaw.map(WrappedHallEntry.fromJson).toList(),
      trophies: trophiesRaw is Map
          ? WrappedTrophiesData.fromJson(Map<String, dynamic>.from(trophiesRaw))
          : null,
      yearTheme: WrappedYearTheme.fromJson(_asMap(json['yearTheme'])),
    );
  }
}

Map<String, dynamic> _asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : const {};
List<Map<String, dynamic>> _asMapList(dynamic v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];
int _asInt(dynamic v, [int fallback = 0]) =>
    v is num ? v.round() : fallback;
String _asStr(dynamic v, [String fallback = '']) =>
    v is String ? v : fallback;
String? _asNullableUrl(dynamic v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;
