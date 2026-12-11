export type WrappedTrophyTier = "platinum" | "gold" | "silver" | "bronze";

export type WrappedTopGame = {
  rank: number;
  title: string;
  hours: number;
  sessions: number;
  trophiesEarned: number;
  sharePercent: number;
  coverUrl: string;
  headerUrl: string;
  accent: string;
};

export type WrappedGenre = {
  id: "rpg" | "action" | "fighting";
  name: string;
  percent: number;
  color: string;
};

export type WrappedRecommendation = {
  tag: string;
  title: string;
  coverUrl: string;
};

export type WrappedMonthSummary = {
  month: string;
  shortLabel: string;
  topGameTitle: string;
  topGameHours: number;
  topGameCoverUrl: string;
  topGameHeaderUrl: string;
  totalHours: number;
  gamesPlayed: number;
  trophiesEarned: number;
  platinum: number;
  gold: number;
  silver: number;
  bronze: number;
};

export type WrappedMilestone = {
  badge: string;
  date: string;
  gameTitle: string;
  trophyName: string;
  trophyDetail: string;
  tier: WrappedTrophyTier;
  coverUrl: string;
};

export type WrappedHallEntry = {
  year: number;
  title: string;
  coverUrl: string;
};

export type WrappedCommunityStat = {
  lead: string;
  headline: string;
  detail: string;
  gameTitle: string;
  imageUrl: string;
};

export type WrappedDemoData = {
  year: number;
  handle: string;
  avatarUrl: string;
  joinedYear: number;
  level: number;
  coverArtTiles: string[];
  gamesPlayed: number;
  gamesAdded: number;
  totalHours: number;
  remoteHours: number;
  activeDays: number;
  longestStreakDays: number;
  topGames: WrappedTopGame[];
  genres: WrappedGenre[];
  genreHighlight: string;
  recommendations: WrappedRecommendation[];
  months: WrappedMonthSummary[];
  totalTrophies: number;
  trophyGrowthPercent: number;
  trophiesByTier: Record<WrappedTrophyTier, number>;
  milestonesCount: number;
  biggestHaulGame: string;
  milestones: WrappedMilestone[];
  hallOfFame: WrappedHallEntry[];
  community: WrappedCommunityStat[];
  outroBackdropUrl: string;
};

const STEAM = "https://shared.akamai.steamstatic.com/store_item_assets/steam/apps";

function cover(appId: number): string {
  return `${STEAM}/${appId}/library_600x900.jpg`;
}

function header(appId: number): string {
  return `${STEAM}/${appId}/header.jpg`;
}

export const WRAPPED_DEMO_2026: WrappedDemoData = {
  year: 2026,
  handle: "griff2803",
  avatarUrl: "/avatars/avatar_14.png",
  joinedYear: 2007,
  level: 908,
  coverArtTiles: [
    header(1817070),
    header(2215430),
    header(2358720),
    header(1245620),
  ],
  gamesPlayed: 45,
  gamesAdded: 7,
  totalHours: 2768,
  remoteHours: 1,
  activeDays: 317,
  longestStreakDays: 109,
  topGames: [
    {
      rank: 1,
      title: "FINAL FANTASY XIV Online - Starter Edition",
      hours: 620,
      sessions: 148,
      trophiesEarned: 52,
      sharePercent: 22,
      coverUrl: cover(39210),
      headerUrl: header(39210),
      accent: "#48d2ff",
    },
    {
      rank: 2,
      title: "Monster Hunter Wilds",
      hours: 163,
      sessions: 56,
      trophiesEarned: 44,
      sharePercent: 6,
      coverUrl: cover(2246340),
      headerUrl: header(2246340),
      accent: "#48d2ff",
    },
    {
      rank: 3,
      title: "Clair Obscur: Expedition 33",
      hours: 162,
      sessions: 51,
      trophiesEarned: 49,
      sharePercent: 6,
      coverUrl: cover(1903340),
      headerUrl: header(1903340),
      accent: "#48d2ff",
    },
    {
      rank: 4,
      title: "God of War Ragnarök",
      hours: 149,
      sessions: 48,
      trophiesEarned: 74,
      sharePercent: 5,
      coverUrl: cover(2322010),
      headerUrl: header(2322010),
      accent: "#48d2ff",
    },
    {
      rank: 5,
      title: "Persona 4 Golden",
      hours: 144,
      sessions: 42,
      trophiesEarned: 50,
      sharePercent: 5,
      coverUrl: cover(1113000),
      headerUrl: header(1113000),
      accent: "#48d2ff",
    },
  ],
  genres: [
    { id: "rpg", name: "RPG", percent: 100, color: "#5ce2ff" },
    { id: "action", name: "Action-Adventure", percent: 72, color: "#c933f5" },
  ],
  genreHighlight:
    "You kept coming back for epic RPGs and adrenaline-fuelled action.",
  recommendations: [
    {
      tag: "For tactical turn-based mastery",
      title: "Baldur's Gate 3",
      coverUrl: cover(1086940),
    },
    {
      tag: "For sweeping dark-fantasy co-op",
      title: "ELDEN RING NIGHTREIGN",
      coverUrl: cover(2622380),
    },
    {
      tag: "For razor-sharp parry combat",
      title: "Sekiro: Shadows Die Twice",
      coverUrl: cover(814380),
    },
  ],
  months: [
    {
      month: "January",
      shortLabel: "January",
      topGameTitle: "ELDEN RING",
      topGameHours: 124,
      topGameCoverUrl: cover(1245620),
      topGameHeaderUrl: header(1245620),
      totalHours: 187,
      gamesPlayed: 5,
      trophiesEarned: 60,
      platinum: 2,
      gold: 8,
      silver: 10,
      bronze: 40,
    },
    {
      month: "February",
      shortLabel: "February",
      topGameTitle: "God of War Ragnarök",
      topGameHours: 114,
      topGameCoverUrl: cover(2322010),
      topGameHeaderUrl: header(2322010),
      totalHours: 150,
      gamesPlayed: 5,
      trophiesEarned: 111,
      platinum: 2,
      gold: 3,
      silver: 23,
      bronze: 83,
    },
    {
      month: "March",
      shortLabel: "March",
      topGameTitle: "Monster Hunter Wilds",
      topGameHours: 98,
      topGameCoverUrl: cover(2246340),
      topGameHeaderUrl: header(2246340),
      totalHours: 196,
      gamesPlayed: 4,
      trophiesEarned: 128,
      platinum: 3,
      gold: 11,
      silver: 30,
      bronze: 84,
    },
    {
      month: "April",
      shortLabel: "April",
      topGameTitle: "FINAL FANTASY XIV Online - Starter Edition",
      topGameHours: 55,
      topGameCoverUrl: cover(39210),
      topGameHeaderUrl: header(39210),
      totalHours: 200,
      gamesPlayed: 10,
      trophiesEarned: 184,
      platinum: 3,
      gold: 11,
      silver: 28,
      bronze: 142,
    },
    {
      month: "May",
      shortLabel: "May",
      topGameTitle: "FINAL FANTASY XIV Online - Starter Edition",
      topGameHours: 249,
      topGameCoverUrl: cover(39210),
      topGameHeaderUrl: header(39210),
      totalHours: 292,
      gamesPlayed: 3,
      trophiesEarned: 98,
      platinum: 1,
      gold: 2,
      silver: 19,
      bronze: 76,
    },
    {
      month: "June",
      shortLabel: "June",
      topGameTitle: "FINAL FANTASY XIV Online - Starter Edition",
      topGameHours: 128,
      topGameCoverUrl: cover(39210),
      topGameHeaderUrl: header(39210),
      totalHours: 241,
      gamesPlayed: 3,
      trophiesEarned: 91,
      platinum: 1,
      gold: 2,
      silver: 13,
      bronze: 75,
    },
    {
      month: "July",
      shortLabel: "July",
      topGameTitle: "Ghost of Tsushima DIRECTOR'S CUT",
      topGameHours: 74,
      topGameCoverUrl: cover(2215430),
      topGameHeaderUrl: header(2215430),
      totalHours: 243,
      gamesPlayed: 9,
      trophiesEarned: 158,
      platinum: 4,
      gold: 19,
      silver: 32,
      bronze: 103,
    },
    {
      month: "August",
      shortLabel: "August",
      topGameTitle: "FINAL FANTASY XIV Online - Starter Edition",
      topGameHours: 99,
      topGameCoverUrl: cover(39210),
      topGameHeaderUrl: header(39210),
      totalHours: 256,
      gamesPlayed: 7,
      trophiesEarned: 284,
      platinum: 5,
      gold: 23,
      silver: 92,
      bronze: 164,
    },
    {
      month: "September",
      shortLabel: "September",
      topGameTitle: "Black Myth: Wukong",
      topGameHours: 94,
      topGameCoverUrl: cover(2358720),
      topGameHeaderUrl: header(2358720),
      totalHours: 283,
      gamesPlayed: 6,
      trophiesEarned: 131,
      platinum: 3,
      gold: 12,
      silver: 52,
      bronze: 64,
    },
    {
      month: "October",
      shortLabel: "October",
      topGameTitle: "Persona 4 Golden",
      topGameHours: 144,
      topGameCoverUrl: cover(1113000),
      topGameHeaderUrl: header(1113000),
      totalHours: 271,
      gamesPlayed: 10,
      trophiesEarned: 209,
      platinum: 6,
      gold: 26,
      silver: 54,
      bronze: 123,
    },
    {
      month: "November",
      shortLabel: "November",
      topGameTitle: "Cyberpunk 2077",
      topGameHours: 129,
      topGameCoverUrl: cover(1091500),
      topGameHeaderUrl: header(1091500),
      totalHours: 295,
      gamesPlayed: 7,
      trophiesEarned: 144,
      platinum: 3,
      gold: 11,
      silver: 34,
      bronze: 96,
    },
    {
      month: "December",
      shortLabel: "December",
      topGameTitle: "Clair Obscur: Expedition 33",
      topGameHours: 88,
      topGameCoverUrl: cover(1903340),
      topGameHeaderUrl: header(1903340),
      totalHours: 154,
      gamesPlayed: 4,
      trophiesEarned: 70,
      platinum: 1,
      gold: 6,
      silver: 33,
      bronze: 30,
    },
  ],
  totalTrophies: 1668,
  trophyGrowthPercent: 5,
  trophiesByTier: {
    platinum: 34,
    gold: 124,
    silver: 392,
    bronze: 1118,
  },
  milestonesCount: 15,
  biggestHaulGame: "God of War Ragnarök",
  milestones: [
    {
      badge: "#001",
      date: "1 Jan",
      gameTitle: "ELDEN RING",
      trophyName: "Elden Lord",
      trophyDetail: "Achieved the 'Elden Lord' ending.",
      tier: "gold",
      coverUrl: cover(1245620),
    },
    {
      badge: "#010",
      date: "3 Jan",
      gameTitle: "ELDEN RING",
      trophyName: "Shardbearer Malenia",
      trophyDetail: "Defeated Shardbearer Malenia.",
      tier: "bronze",
      coverUrl: cover(1245620),
    },
    {
      badge: "#050",
      date: "26 Jan",
      gameTitle: "God of War Ragnarök",
      trophyName: "Back in Action",
      trophyDetail: "Survive Fimbulwinter's first clash.",
      tier: "bronze",
      coverUrl: cover(2322010),
    },
    {
      badge: "#100",
      date: "9 Feb",
      gameTitle: "God of War Ragnarök",
      trophyName: "The Bear and the Wolf",
      trophyDetail: "Collect all trophies in the Nine Realms.",
      tier: "silver",
      coverUrl: cover(2322010),
    },
    {
      badge: "#300",
      date: "24 Mar",
      gameTitle: "Monster Hunter Wilds",
      trophyName: "Apex Hunter",
      trophyDetail: "Completed 50 high-rank investigations.",
      tier: "bronze",
      coverUrl: cover(2246340),
    },
    {
      badge: "#400",
      date: "5 Apr",
      gameTitle: "Red Dead Redemption 2",
      trophyName: "Legend of the West",
      trophyDetail: "Completed all stranger missions across the frontier.",
      tier: "silver",
      coverUrl: cover(1174180),
    },
    {
      badge: "#600",
      date: "19 May",
      gameTitle: "Ghost of Tsushima DIRECTOR'S CUT",
      trophyName: "All Quests Completed",
      trophyDetail: "Completed all tales across Tsushima and Iki Island.",
      tier: "silver",
      coverUrl: cover(2215430),
    },
    {
      badge: "#1000",
      date: "20 Aug",
      gameTitle: "Black Myth: Wukong",
      trophyName: "Destined One",
      trophyDetail: "Overcame every trial along the western journey.",
      tier: "silver",
      coverUrl: cover(2358720),
    },
    {
      badge: "LAST EARNED",
      date: "6 Dec",
      gameTitle: "Clair Obscur: Expedition 33",
      trophyName: "Expedition Complete",
      trophyDetail: "Obtain all trophies.",
      tier: "platinum",
      coverUrl: cover(1903340),
    },
  ],
  hallOfFame: [
    { year: 2026, title: "FINAL FANTASY XIV", coverUrl: cover(39210) },
    { year: 2025, title: "Balatro", coverUrl: cover(2379780) },
    { year: 2024, title: "Monster Hunter: World", coverUrl: cover(582010) },
    { year: 2023, title: "ELDEN RING", coverUrl: cover(1245620) },
    { year: 2022, title: "God of War", coverUrl: cover(1593500) },
    { year: 2021, title: "Hades", coverUrl: cover(1145360) },
    { year: 2019, title: "Sekiro", coverUrl: cover(814380) },
  ],
  community: [
    {
      lead: "Together, we played",
      headline: "17M+",
      detail: "sessions tracked in SaveState",
      gameTitle: "HELLDIVERS 2",
      imageUrl: header(553850),
    },
    {
      lead: "Across the community",
      headline: "4.2M+",
      detail: "platinum trophies recovered",
      gameTitle: "ELDEN RING",
      imageUrl: header(1245620),
    },
    {
      lead: "Your top co-op world",
      headline: "980K+",
      detail: "hours logged in Eorzea",
      gameTitle: "FINAL FANTASY XIV",
      imageUrl: header(39210),
    },
  ],
  outroBackdropUrl: header(1817070),
};
