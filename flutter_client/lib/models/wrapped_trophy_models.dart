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

class WrappedTrophyHighlight {
  final String game;
  final String? coverUrl;
  final String tier;
  final String title;
  final String desc;
  final String? date;

  const WrappedTrophyHighlight({
    required this.game,
    required this.coverUrl,
    required this.tier,
    required this.title,
    required this.desc,
    this.date,
  });

  factory WrappedTrophyHighlight.fromJson(Map<String, dynamic> json) {
    final rawCover = json['coverUrl'];
    final rawDate = json['date'];
    return WrappedTrophyHighlight(
      game: _asStr(json['game']),
      coverUrl: rawCover is String && rawCover.trim().isNotEmpty
          ? rawCover.trim()
          : null,
      tier: _asStr(json['tier'], 'gold'),
      title: _asStr(json['title']),
      desc: _asStr(json['desc']),
      date: rawDate is String && rawDate.trim().isNotEmpty
          ? rawDate.trim()
          : null,
    );
  }
}

class WrappedTrophiesData {
  final bool available;

  /// True only when per-user earn timestamps exist for the target year.
  final bool hasEarnDates;
  final int total;
  final int? level;
  final double? growthPct;
  final int platinum;
  final int gold;
  final int silver;
  final int bronze;
  final List<WrappedTrophyHighlight> highlights;
  final String biggestHaulGame;

  const WrappedTrophiesData({
    required this.available,
    required this.hasEarnDates,
    required this.total,
    required this.level,
    required this.growthPct,
    required this.platinum,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.highlights,
    required this.biggestHaulGame,
  });

  bool get hasHighlights => available && hasEarnDates && highlights.isNotEmpty;

  factory WrappedTrophiesData.fromJson(Map<String, dynamic> json) {
    final tiers = json['tiers'] is Map
        ? Map<String, dynamic>.from(json['tiers'] as Map)
        : const <String, dynamic>{};
    final rawHighlights = json['highlights'];
    final rawLevel = json['level'];
    final rawGrowth = json['growthPct'];
    return WrappedTrophiesData(
      available: json['available'] == true,
      hasEarnDates: json['hasEarnDates'] == true,
      total: _asInt(json['total']),
      level: rawLevel is num ? rawLevel.round() : null,
      growthPct: rawGrowth is num ? rawGrowth.toDouble() : null,
      platinum: _asInt(tiers['platinum']),
      gold: _asInt(tiers['gold']),
      silver: _asInt(tiers['silver']),
      bronze: _asInt(tiers['bronze']),
      highlights: rawHighlights is List
          ? rawHighlights
              .whereType<Map>()
              .map((e) => WrappedTrophyHighlight.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .toList()
          : const [],
      biggestHaulGame: _asStr(json['biggestHaulGame']),
    );
  }
}

int _asInt(dynamic v, [int fallback = 0]) =>
    v is num ? v.round() : fallback;
String _asStr(dynamic v, [String fallback = '']) =>
    v is String ? v : fallback;
