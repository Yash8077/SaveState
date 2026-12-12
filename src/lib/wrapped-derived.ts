export type WrappedTrophyTier = "platinum" | "gold" | "silver" | "bronze";

export type WrappedTrophyCounts = {
  total: number;
  platinum: number;
  gold: number;
  silver: number;
  bronze: number;
};

export type WrappedTopGame = {
  rank: number;
  title: string;
  hours: number;
  pctOfTotal: number;
  sessions: number;
  coverUrl: string | null;
  trophies: number | null;
};

export type WrappedGenre = {
  name: string;
  pct: number;
};

export type WrappedRhythm = {
  daysPlayed: number;
  longestStreak: number;
  weekdayHours: number[];
  biggestDay: {
    date: string;
    hours: number;
    game: string;
  };
  mostReturnedGame: {
    title: string;
    daysPlayed: number;
  };
};

export type WrappedMonthSummary = {
  month: number;
  hours: number;
  gamesPlayed: number;
  topGame: {
    title: string;
    hours: number;
    coverUrl: string | null;
  };
  trophies: WrappedTrophyCounts | null;
};

export type WrappedHallEntry = {
  year: number;
  title: string;
  coverUrl: string | null;
};

export type WrappedTrophyHighlight = {
  game: string;
  coverUrl: string | null;
  tier: WrappedTrophyTier;
  title: string;
  desc: string;
  /** Kept optional in the schema so earn timestamps can appear when recorded. */
  date?: string | null;
};

export type WrappedTrophiesData = {
  available: boolean;
  total: number;
  level: number;
  growthPct: number;
  tiers: {
    platinum: number;
    gold: number;
    silver: number;
    bronze: number;
  };
  highlights: WrappedTrophyHighlight[] | null;
  biggestHaulGame: string;
};

export type WrappedYearTheme = {
  word: string;
  glitchPattern: 0 | 1 | 2;
  accentOrder: [number, number, number];
};

export type WrappedData = {
  schema: number;
  year: number;
  profile: {
    name: string;
    joinedYear: number | null;
    avatarAsset: string;
  };
  totals: {
    hours: number;
    gamesPlayed: number;
    newGamesTried: number;
  };
  topGames: WrappedTopGame[];
  genres: WrappedGenre[];
  rhythm: WrappedRhythm;
  months: WrappedMonthSummary[];
  hallOfFame: WrappedHallEntry[];
  trophies: WrappedTrophiesData | null;
  yearTheme: WrappedYearTheme;
};

export type WrappedSlideId =
  | "cover"
  | "looking-back"
  | "most-played"
  | "top-details"
  | "hall-of-fame"
  | "top-genres"
  | "year-happened"
  | "how-it-played-out"
  | "monthly-breakdown"
  | "your-rhythm"
  | "trophies-happened"
  | "you-earned-them"
  | "remember-moments"
  | "thank-you";

export const WEEKDAY_SHORT = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"] as const;
export const WEEKDAY_FULL = [
  "Monday",
  "Tuesday",
  "Wednesday",
  "Thursday",
  "Friday",
  "Saturday",
  "Sunday",
] as const;

export const MONTH_FULL = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
] as const;

export const MONTH_SHORT = [
  "JAN",
  "FEB",
  "MAR",
  "APR",
  "MAY",
  "JUN",
  "JUL",
  "AUG",
  "SEP",
  "OCT",
  "NOV",
  "DEC",
] as const;

export function monthFullName(monthNumber: number): string {
  return MONTH_FULL[(monthNumber - 1) % 12] ?? MONTH_FULL[0];
}

export function monthShortName(monthNumber: number): string {
  return MONTH_SHORT[(monthNumber - 1) % 12] ?? MONTH_SHORT[0];
}

export function hasTrophySection(data: WrappedData): boolean {
  return Boolean(data.trophies && data.trophies.available);
}

export function hasTrophyHighlights(data: WrappedData): boolean {
  return (
    hasTrophySection(data) &&
    Boolean(data.trophies?.highlights && data.trophies.highlights.length > 0)
  );
}

export function visibleSlideIds(data: WrappedData): WrappedSlideId[] {
  const slides: WrappedSlideId[] = [
    "cover",
    "looking-back",
    "most-played",
    "top-details",
  ];
  if (data.hallOfFame.length >= 2) {
    slides.push("hall-of-fame");
  }
  slides.push(
    "top-genres",
    "year-happened",
    "how-it-played-out",
    "monthly-breakdown",
    "your-rhythm",
  );
  if (hasTrophySection(data)) {
    slides.push("trophies-happened", "you-earned-them");
    if (hasTrophyHighlights(data)) {
      slides.push("remember-moments");
    }
  }
  slides.push("thank-you");
  return slides;
}

export function isEmptyWrapped(data: WrappedData | null | undefined): boolean {
  if (!data) return true;
  return data.totals.hours <= 0 || data.totals.gamesPlayed <= 0 || data.topGames.length === 0;
}

export function computeSharePct(hours: number, totalHours: number): number {
  if (totalHours <= 0 || hours <= 0) return 0;
  return Math.max(1, Math.round((hours / totalHours) * 100));
}

const NB_HYPHEN = "\u2011";

export function streakLabel(longestStreak: number): string {
  if (longestStreak >= 30) {
    return `Unstoppable ${longestStreak}${NB_HYPHEN}day streak`;
  }
  if (longestStreak >= 14) {
    return `Locked-in ${longestStreak}${NB_HYPHEN}day streak`;
  }
  if (longestStreak >= 7) {
    return `Steady ${longestStreak}${NB_HYPHEN}day streak`;
  }
  if (longestStreak >= 2) {
    return `${longestStreak}${NB_HYPHEN}day streak`;
  }
  return "Every session counts";
}

export function busiestWeekday(weekdayHours: readonly number[]): {
  index: number;
  shortLabel: string;
  fullLabel: string;
  hours: number;
  pct: number;
} {
  let bestIdx = 0;
  let bestVal = -1;
  let sum = 0;
  for (let i = 0; i < 7; i++) {
    const val = weekdayHours[i] ?? 0;
    sum += val;
    if (val > bestVal) {
      bestVal = val;
      bestIdx = i;
    }
  }
  const safeHours = Math.max(0, bestVal);
  return {
    index: bestIdx,
    shortLabel: WEEKDAY_SHORT[bestIdx] ?? "Mon",
    fullLabel: WEEKDAY_FULL[bestIdx] ?? "Monday",
    hours: safeHours,
    pct: sum > 0 ? Math.round((safeHours / sum) * 100) : 0,
  };
}

export function busiestMonth(months: readonly WrappedMonthSummary[]): {
  month: number;
  name: string;
  hours: number;
  topGameTitle: string;
} | null {
  if (!months.length) return null;
  let best = months[0]!;
  for (const m of months) {
    if (m.hours > best.hours) best = m;
  }
  return {
    month: best.month,
    name: monthFullName(best.month),
    hours: best.hours,
    topGameTitle: best.topGame.title,
  };
}

export function formatWrappedDay(isoDate: string): string {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(isoDate.trim());
  if (!m) return isoDate;
  const monthIdx = Number(m[2]) - 1;
  const day = Number(m[3]);
  const shortMonth = MONTH_SHORT[monthIdx] ?? m[2];
  return `${day} ${shortMonth[0]}${shortMonth.slice(1).toLowerCase()}`;
}

export function titlePosterSpec(title: string): {
  hue: number;
  motif: "circle" | "diagonal";
  monogram: string;
} {
  let h = 2166136261;
  for (let i = 0; i < title.length; i++) {
    h ^= title.charCodeAt(i);
    h = Math.imul(h, 16777619) >>> 0;
  }
  const hue = h % 360;
  const motif = ((h >>> 4) & 1) === 0 ? "circle" : "diagonal";
  const words = title
    .replace(/[^A-Za-z0-9 ]+/g, " ")
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  const monogram =
    words.length >= 2
      ? `${words[0]![0] ?? ""}${words[1]![0] ?? ""}`.toUpperCase()
      : (words[0]?.slice(0, 2) ?? "SS").toUpperCase();
  return { hue, motif, monogram };
}
