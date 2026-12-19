/** 2026 Wrap-Up log (August–December). Figures are the player's recorded year, not estimates. */

export type WrapGame = {
  key: string;
  title: string;
  hours: number;
  pct: number;
  sessions: number | null;
  trophies?: number;
};

export const wrap2026 = {
  name: "Yash Mishra",
  hours: 126,
  games: 15,
  days: 49,
  streak: 7,
  avg: 2.6,
  top: [
    { key: "unc", title: "Uncharted: The Nathan Drake Collection", hours: 44, pct: 35, sessions: 28, trophies: 51 },
    { key: "gow", title: "God of War", hours: 34, pct: 27, sessions: 10 },
    { key: "astro", title: "ASTRO BOT", hours: 24, pct: 19, sessions: 36 },
    { key: "spid", title: "Marvel's Spider-Man 2", hours: 12, pct: 10, sessions: 8 },
    { key: "007", title: "007 First Light", hours: 3, pct: 2, sessions: null },
  ] satisfies WrapGame[],
  months: [
    { month: "August", hours: 72, games: 7, art: "gow", top: "God of War", topHours: 34 },
    { month: "September", hours: 22, games: 4, art: "unc", top: "Uncharted", topHours: 18 },
    { month: "October", hours: 6, games: 3, art: "unc", top: "Uncharted", topHours: 5 },
    { month: "November", hours: 10, games: 4, art: "unc", top: "Uncharted", topHours: 6 },
    { month: "December", hours: 16, games: 8, art: "spid", top: "Spider-Man 2", topHours: 12 },
  ],
  weekdays: [
    { day: "Mon", hours: 8 },
    { day: "Tue", hours: 30 },
    { day: "Wed", hours: 20 },
    { day: "Thu", hours: 14 },
    { day: "Fri", hours: 3 },
    { day: "Sat", hours: 27 },
    { day: "Sun", hours: 23 },
  ],
  genres: [
    { name: "Adventure", pct: 37 },
    { name: "Role-playing (RPG)", pct: 24 },
    { name: "Hack and slash", pct: 24 },
    { name: "Action", pct: 10 },
  ],
  tiers: { platinum: 1, gold: 5, silver: 27, bronze: 125 },
  trophies: 158,
  highlights: [
    { art: "astro", tier: "platinum", title: "Astro-nomical!", detail: "Earned all Trophies. Well done and see you in Astro's next adventure!" },
    { art: "unc", tier: "gold", title: "Master Thief Collection", detail: "Find all Treasures and the Strange Relic" },
    { art: "gow", tier: "gold", title: "Last Wish", detail: "Spread the ashes" },
  ],
  rhythm: {
    busiestWeekday: "Tuesday",
    busiestHours: 30,
    busiestPct: 24,
    biggestDay: "29 Aug",
    biggestHours: 15,
    biggestGame: "Uncharted",
    returned: "ASTRO BOT",
    returnedDays: 18,
    busiestMonth: "August",
    busiestMonthHours: 72,
    busiestMonthGame: "God of War",
  },
} as const;

const ART: Record<string, string> = {
  unc: "/wrap/unc.jpg",
  gow: "/wrap/gow.jpg",
  astro: "/wrap/astro.jpg",
  spid: "/wrap/spid.jpg",
  ps5: "/wrap/ps5.webp",
  platinum: "/wrap/platinum.png",
  gold: "/wrap/gold.png",
  silver: "/wrap/silver.png",
  bronze: "/wrap/bronze.png",
};

export function wrapArt(key: string): string | null {
  return ART[key] ?? null;
}

export const WRAP_SLIDES = 11;
