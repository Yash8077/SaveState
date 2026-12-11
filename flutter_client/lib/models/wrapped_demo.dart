import 'package:flutter/material.dart';

class WrappedTopGame {
  final int rank;
  final String title;
  final int hours;
  final int sessions;
  final int trophiesEarned;
  final int sharePercent;
  final String coverUrl;
  final String headerUrl;
  final Color accent;

  const WrappedTopGame({
    required this.rank,
    required this.title,
    required this.hours,
    required this.sessions,
    required this.trophiesEarned,
    required this.sharePercent,
    required this.coverUrl,
    required this.headerUrl,
    required this.accent,
  });
}

class WrappedGenre {
  final String id;
  final String name;
  final int percent;
  final Color color;

  const WrappedGenre({
    required this.id,
    required this.name,
    required this.percent,
    required this.color,
  });
}

class WrappedRecommendation {
  final String tag;
  final String title;
  final String coverUrl;

  const WrappedRecommendation({
    required this.tag,
    required this.title,
    required this.coverUrl,
  });
}

class WrappedMonthSummary {
  final String month;
  final String topGameTitle;
  final int topGameHours;
  final String topGameCoverUrl;
  final String topGameHeaderUrl;
  final int totalHours;
  final int gamesPlayed;
  final int trophiesEarned;
  final int platinum;
  final int gold;
  final int silver;
  final int bronze;

  const WrappedMonthSummary({
    required this.month,
    required this.topGameTitle,
    required this.topGameHours,
    required this.topGameCoverUrl,
    required this.topGameHeaderUrl,
    required this.totalHours,
    required this.gamesPlayed,
    required this.trophiesEarned,
    required this.platinum,
    required this.gold,
    required this.silver,
    required this.bronze,
  });
}

class WrappedMilestone {
  final String badge;
  final String date;
  final String gameTitle;
  final String trophyName;
  final String trophyDetail;
  final String tier;
  final String coverUrl;

  const WrappedMilestone({
    required this.badge,
    required this.date,
    required this.gameTitle,
    required this.trophyName,
    required this.trophyDetail,
    required this.tier,
    required this.coverUrl,
  });
}

class WrappedHallEntry {
  final int year;
  final String title;
  final String coverUrl;

  const WrappedHallEntry({
    required this.year,
    required this.title,
    required this.coverUrl,
  });
}

class WrappedCommunityStat {
  final String lead;
  final String headline;
  final String detail;
  final String gameTitle;
  final String imageUrl;

  const WrappedCommunityStat({
    required this.lead,
    required this.headline,
    required this.detail,
    required this.gameTitle,
    required this.imageUrl,
  });
}

class WrappedDemoData {
  final int year;
  final String handle;
  final String avatarAsset;
  final int joinedYear;
  final int level;
  final List<String> coverArtTiles;
  final int gamesPlayed;
  final int gamesAdded;
  final int totalHours;
  final int remoteHours;
  final int activeDays;
  final int longestStreakDays;
  final List<WrappedTopGame> topGames;
  final List<WrappedGenre> genres;
  final List<WrappedRecommendation> recommendations;
  final List<WrappedMonthSummary> months;
  final int totalTrophies;
  final int trophyGrowthPercent;
  final int platinum;
  final int gold;
  final int silver;
  final int bronze;
  final int milestonesCount;
  final String biggestHaulGame;
  final List<WrappedMilestone> milestones;
  final List<WrappedHallEntry> hallOfFame;
  final List<WrappedCommunityStat> community;
  final String outroBackdropUrl;

  const WrappedDemoData({
    required this.year,
    required this.handle,
    required this.avatarAsset,
    required this.joinedYear,
    required this.level,
    required this.coverArtTiles,
    required this.gamesPlayed,
    required this.gamesAdded,
    required this.totalHours,
    required this.remoteHours,
    required this.activeDays,
    required this.longestStreakDays,
    required this.topGames,
    required this.genres,
    required this.recommendations,
    required this.months,
    required this.totalTrophies,
    required this.trophyGrowthPercent,
    required this.platinum,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.milestonesCount,
    required this.biggestHaulGame,
    required this.milestones,
    required this.hallOfFame,
    required this.community,
    required this.outroBackdropUrl,
  });
}

const _steam = 'https://shared.akamai.steamstatic.com/store_item_assets/steam/apps';
String _cover(int id) => '$_steam/$id/library_600x900.jpg';
String _header(int id) => '$_steam/$id/header.jpg';

final wrappedDemo2026 = WrappedDemoData(
  year: 2026,
  handle: 'griff2803',
  avatarAsset: 'assets/avatars/avatar_14.png',
  joinedYear: 2007,
  level: 908,
  coverArtTiles: [
    _header(1817070),
    _header(2215430),
    _header(2358720),
    _header(1245620),
  ],
  gamesPlayed: 45,
  gamesAdded: 7,
  totalHours: 2768,
  remoteHours: 1,
  activeDays: 317,
  longestStreakDays: 109,
  topGames: [
    WrappedTopGame(
      rank: 1,
      title: 'FINAL FANTASY XIV Online - Starter Edition',
      hours: 620,
      sessions: 148,
      trophiesEarned: 52,
      sharePercent: 22,
      coverUrl: _cover(39210),
      headerUrl: _header(39210),
      accent: const Color(0xFF48D2FF),
    ),
    WrappedTopGame(
      rank: 2,
      title: 'Monster Hunter Wilds',
      hours: 163,
      sessions: 56,
      trophiesEarned: 44,
      sharePercent: 6,
      coverUrl: _cover(2246340),
      headerUrl: _header(2246340),
      accent: const Color(0xFF48D2FF),
    ),
    WrappedTopGame(
      rank: 3,
      title: 'Clair Obscur: Expedition 33',
      hours: 162,
      sessions: 51,
      trophiesEarned: 49,
      sharePercent: 6,
      coverUrl: _cover(1903340),
      headerUrl: _header(1903340),
      accent: const Color(0xFF48D2FF),
    ),
    WrappedTopGame(
      rank: 4,
      title: 'God of War Ragnarök',
      hours: 149,
      sessions: 48,
      trophiesEarned: 74,
      sharePercent: 5,
      coverUrl: _cover(2322010),
      headerUrl: _header(2322010),
      accent: const Color(0xFF48D2FF),
    ),
    WrappedTopGame(
      rank: 5,
      title: 'Persona 4 Golden',
      hours: 144,
      sessions: 42,
      trophiesEarned: 50,
      sharePercent: 5,
      coverUrl: _cover(1113000),
      headerUrl: _header(1113000),
      accent: const Color(0xFF48D2FF),
    ),
  ],
  genres: const [
    WrappedGenre(
      id: 'rpg',
      name: 'RPG',
      percent: 100,
      color: Color(0xFF5CE2FF),
    ),
    WrappedGenre(
      id: 'action',
      name: 'Action-Adventure',
      percent: 72,
      color: Color(0xFFC933F5),
    ),
  ],
  recommendations: [
    WrappedRecommendation(
      tag: 'For tactical turn-based mastery',
      title: "Baldur's Gate 3",
      coverUrl: _cover(1086940),
    ),
    WrappedRecommendation(
      tag: 'For sweeping dark-fantasy co-op',
      title: 'ELDEN RING NIGHTREIGN',
      coverUrl: _cover(2622380),
    ),
    WrappedRecommendation(
      tag: 'For razor-sharp parry combat',
      title: 'Sekiro: Shadows Die Twice',
      coverUrl: _cover(814380),
    ),
  ],
  months: [
    WrappedMonthSummary(
      month: 'January',
      topGameTitle: 'ELDEN RING',
      topGameHours: 124,
      topGameCoverUrl: _cover(1245620),
      topGameHeaderUrl: _header(1245620),
      totalHours: 187,
      gamesPlayed: 5,
      trophiesEarned: 60,
      platinum: 2,
      gold: 8,
      silver: 10,
      bronze: 40,
    ),
    WrappedMonthSummary(
      month: 'February',
      topGameTitle: 'God of War Ragnarök',
      topGameHours: 114,
      topGameCoverUrl: _cover(2322010),
      topGameHeaderUrl: _header(2322010),
      totalHours: 150,
      gamesPlayed: 5,
      trophiesEarned: 111,
      platinum: 2,
      gold: 3,
      silver: 23,
      bronze: 83,
    ),
    WrappedMonthSummary(
      month: 'March',
      topGameTitle: 'Monster Hunter Wilds',
      topGameHours: 98,
      topGameCoverUrl: _cover(2246340),
      topGameHeaderUrl: _header(2246340),
      totalHours: 196,
      gamesPlayed: 4,
      trophiesEarned: 128,
      platinum: 3,
      gold: 11,
      silver: 30,
      bronze: 84,
    ),
    WrappedMonthSummary(
      month: 'April',
      topGameTitle: 'FINAL FANTASY XIV Online - Starter Edition',
      topGameHours: 55,
      topGameCoverUrl: _cover(39210),
      topGameHeaderUrl: _header(39210),
      totalHours: 200,
      gamesPlayed: 10,
      trophiesEarned: 184,
      platinum: 3,
      gold: 11,
      silver: 28,
      bronze: 142,
    ),
    WrappedMonthSummary(
      month: 'May',
      topGameTitle: 'FINAL FANTASY XIV Online - Starter Edition',
      topGameHours: 249,
      topGameCoverUrl: _cover(39210),
      topGameHeaderUrl: _header(39210),
      totalHours: 292,
      gamesPlayed: 3,
      trophiesEarned: 98,
      platinum: 1,
      gold: 2,
      silver: 19,
      bronze: 76,
    ),
    WrappedMonthSummary(
      month: 'June',
      topGameTitle: 'FINAL FANTASY XIV Online - Starter Edition',
      topGameHours: 128,
      topGameCoverUrl: _cover(39210),
      topGameHeaderUrl: _header(39210),
      totalHours: 241,
      gamesPlayed: 3,
      trophiesEarned: 91,
      platinum: 1,
      gold: 2,
      silver: 13,
      bronze: 75,
    ),
    WrappedMonthSummary(
      month: 'July',
      topGameTitle: "Ghost of Tsushima DIRECTOR'S CUT",
      topGameHours: 74,
      topGameCoverUrl: _cover(2215430),
      topGameHeaderUrl: _header(2215430),
      totalHours: 243,
      gamesPlayed: 9,
      trophiesEarned: 158,
      platinum: 4,
      gold: 19,
      silver: 32,
      bronze: 103,
    ),
    WrappedMonthSummary(
      month: 'August',
      topGameTitle: 'FINAL FANTASY XIV Online - Starter Edition',
      topGameHours: 99,
      topGameCoverUrl: _cover(39210),
      topGameHeaderUrl: _header(39210),
      totalHours: 256,
      gamesPlayed: 7,
      trophiesEarned: 284,
      platinum: 5,
      gold: 23,
      silver: 92,
      bronze: 164,
    ),
    WrappedMonthSummary(
      month: 'September',
      topGameTitle: 'Black Myth: Wukong',
      topGameHours: 94,
      topGameCoverUrl: _cover(2358720),
      topGameHeaderUrl: _header(2358720),
      totalHours: 283,
      gamesPlayed: 6,
      trophiesEarned: 131,
      platinum: 3,
      gold: 12,
      silver: 52,
      bronze: 64,
    ),
    WrappedMonthSummary(
      month: 'October',
      topGameTitle: 'Persona 4 Golden',
      topGameHours: 144,
      topGameCoverUrl: _cover(1113000),
      topGameHeaderUrl: _header(1113000),
      totalHours: 271,
      gamesPlayed: 10,
      trophiesEarned: 209,
      platinum: 6,
      gold: 26,
      silver: 54,
      bronze: 123,
    ),
    WrappedMonthSummary(
      month: 'November',
      topGameTitle: 'Cyberpunk 2077',
      topGameHours: 129,
      topGameCoverUrl: _cover(1091500),
      topGameHeaderUrl: _header(1091500),
      totalHours: 295,
      gamesPlayed: 7,
      trophiesEarned: 144,
      platinum: 3,
      gold: 11,
      silver: 34,
      bronze: 96,
    ),
    WrappedMonthSummary(
      month: 'December',
      topGameTitle: 'Clair Obscur: Expedition 33',
      topGameHours: 88,
      topGameCoverUrl: _cover(1903340),
      topGameHeaderUrl: _header(1903340),
      totalHours: 154,
      gamesPlayed: 4,
      trophiesEarned: 70,
      platinum: 1,
      gold: 6,
      silver: 33,
      bronze: 30,
    ),
  ],
  totalTrophies: 1668,
  trophyGrowthPercent: 5,
  platinum: 34,
  gold: 124,
  silver: 392,
  bronze: 1118,
  milestonesCount: 15,
  biggestHaulGame: 'God of War Ragnarök',
  milestones: [
    WrappedMilestone(
      badge: '#001',
      date: '1 Jan',
      gameTitle: 'ELDEN RING',
      trophyName: 'Elden Lord',
      trophyDetail: "Achieved the 'Elden Lord' ending.",
      tier: 'gold',
      coverUrl: _cover(1245620),
    ),
    WrappedMilestone(
      badge: '#010',
      date: '3 Jan',
      gameTitle: 'ELDEN RING',
      trophyName: 'Shardbearer Malenia',
      trophyDetail: 'Defeated Shardbearer Malenia.',
      tier: 'bronze',
      coverUrl: _cover(1245620),
    ),
    WrappedMilestone(
      badge: '#050',
      date: '26 Jan',
      gameTitle: 'God of War Ragnarök',
      trophyName: 'Back in Action',
      trophyDetail: "Survive Fimbulwinter's first clash.",
      tier: 'bronze',
      coverUrl: _cover(2322010),
    ),
    WrappedMilestone(
      badge: '#100',
      date: '9 Feb',
      gameTitle: 'God of War Ragnarök',
      trophyName: 'The Bear and the Wolf',
      trophyDetail: 'Collect all trophies in the Nine Realms.',
      tier: 'silver',
      coverUrl: _cover(2322010),
    ),
    WrappedMilestone(
      badge: '#300',
      date: '24 Mar',
      gameTitle: 'Monster Hunter Wilds',
      trophyName: 'Apex Hunter',
      trophyDetail: 'Completed 50 high-rank investigations.',
      tier: 'bronze',
      coverUrl: _cover(2246340),
    ),
    WrappedMilestone(
      badge: '#400',
      date: '5 Apr',
      gameTitle: 'Red Dead Redemption 2',
      trophyName: 'Legend of the West',
      trophyDetail: 'Completed all stranger missions across the frontier.',
      tier: 'silver',
      coverUrl: _cover(1174180),
    ),
    WrappedMilestone(
      badge: '#600',
      date: '19 May',
      gameTitle: "Ghost of Tsushima DIRECTOR'S CUT",
      trophyName: 'All Quests Completed',
      trophyDetail: 'Completed all tales across Tsushima and Iki Island.',
      tier: 'silver',
      coverUrl: _cover(2215430),
    ),
    WrappedMilestone(
      badge: '#1000',
      date: '20 Aug',
      gameTitle: 'Black Myth: Wukong',
      trophyName: 'Destined One',
      trophyDetail: 'Overcame every trial along the western journey.',
      tier: 'silver',
      coverUrl: _cover(2358720),
    ),
    WrappedMilestone(
      badge: 'LAST EARNED',
      date: '6 Dec',
      gameTitle: 'Clair Obscur: Expedition 33',
      trophyName: 'Expedition Complete',
      trophyDetail: 'Obtain all trophies.',
      tier: 'platinum',
      coverUrl: _cover(1903340),
    ),
  ],
  hallOfFame: [
    WrappedHallEntry(year: 2026, title: 'FINAL FANTASY XIV', coverUrl: _cover(39210)),
    WrappedHallEntry(year: 2025, title: 'Balatro', coverUrl: _cover(2379780)),
    WrappedHallEntry(year: 2024, title: 'Monster Hunter: World', coverUrl: _cover(582010)),
    WrappedHallEntry(year: 2023, title: 'ELDEN RING', coverUrl: _cover(1245620)),
    WrappedHallEntry(year: 2022, title: 'God of War', coverUrl: _cover(1593500)),
    WrappedHallEntry(year: 2021, title: 'Hades', coverUrl: _cover(1145360)),
    WrappedHallEntry(year: 2019, title: 'Sekiro', coverUrl: _cover(814380)),
  ],
  community: [
    WrappedCommunityStat(
      lead: 'Together, we played',
      headline: '17M+',
      detail: 'sessions tracked in SaveState',
      gameTitle: 'HELLDIVERS 2',
      imageUrl: _header(553850),
    ),
    WrappedCommunityStat(
      lead: 'Across the community',
      headline: '4.2M+',
      detail: 'platinum trophies recovered',
      gameTitle: 'ELDEN RING',
      imageUrl: _header(1245620),
    ),
    WrappedCommunityStat(
      lead: 'Your top co-op world',
      headline: '980K+',
      detail: 'hours logged in Eorzea',
      gameTitle: 'FINAL FANTASY XIV',
      imageUrl: _header(39210),
    ),
  ],
  outroBackdropUrl: _header(1817070),
);
