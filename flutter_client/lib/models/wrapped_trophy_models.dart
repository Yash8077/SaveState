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
    final tiers = json['tiers'] is Map<String, dynamic>
        ? json['tiers'] as Map<String, dynamic>
        : const <String, dynamic>{};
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

int _asInt(dynamic v, [int fallback = 0]) =>
    v is num ? v.round() : fallback;
String _asStr(dynamic v, [String fallback = '']) =>
    v is String ? v : fallback;
