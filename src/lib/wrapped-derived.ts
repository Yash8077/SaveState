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
  sessions: number | null;
  coverUrl: string | null;
  trophies: number | null;
  catalogId?: string | null;
};

export type WrappedGenre = {
  name: string;
  pct: number;
  topGameCover?: string | null;
};

export type WrappedMosaicGame = {
  title: string;
  coverUrl: string | null;
  catalogId?: string | null;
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
  hours?: number | null;
  themeId?: string | null;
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
  /** True only when per-user earn timestamps exist for the target year. */
  hasEarnDates: boolean;
  total: number;
  level: number | null;
  growthPct: number | null;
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
  word?: string | null;
  glitchPattern: 0 | 1 | 2;
  accentOrder: [number, number, number];
};

export type WrappedData = {
  schema: number;
  year: number;
  themeId?: string | null;
  title?: string | null;
  status?: "so_far" | "provisional" | "locked" | null;
  availableAt?: string | null;
  profile: {
    name: string;
    joinedYear: number | null;
    avatarAsset: string;
  };
  totals: {
    hours: number;
    gamesPlayed: number;
    newGamesTried: number | null;
    avgHoursPerActiveDay?: number | null;
  };
  topGames: WrappedTopGame[];
  mosaicGames?: WrappedMosaicGame[];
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
  return Boolean(
    data.trophies && data.trophies.available && data.trophies.hasEarnDates,
  );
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
    "top-genres",
    "year-happened",
    "how-it-played-out",
    "monthly-breakdown",
    "your-rhythm",
  ];
  if (hasTrophySection(data)) {
    slides.push("trophies-happened", "you-earned-them");
    if (hasTrophyHighlights(data)) {
      slides.push("remember-moments");
    }
  }
  if (data.hallOfFame.length >= 1) {
    slides.push("hall-of-fame");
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
    return `Longest streak: ${longestStreak} days`;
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

/**
 * Unique titles with play time in the year for Looking Back's poster mosaic,
 * capped by both `limit` and `totals.gamesPlayed`.
 */
export function lookingBackMosaic(
  data: WrappedData,
  limit = 15,
): WrappedMosaicGame[] {
  const cap = Math.min(limit, Math.max(0, data.totals.gamesPlayed));
  if (cap === 0) return [];
  const source: Array<{ title: string; coverUrl: string | null; catalogId?: string | null }> =
    data.mosaicGames && data.mosaicGames.length > 0
      ? data.mosaicGames
      : [
          ...data.topGames.map((g) => ({
            title: g.title,
            coverUrl: g.coverUrl,
            catalogId: g.catalogId ?? null,
          })),
          ...data.months.map((m) => ({
            title: m.topGame.title,
            coverUrl: m.topGame.coverUrl,
            catalogId: null,
          })),
        ];
  const seen = new Set<string>();
  const seenCovers = new Set<string>();
  const out: WrappedMosaicGame[] = [];
  for (const item of source) {
    const key = item.title.toLowerCase().replace(/[^a-z0-9]+/g, "");
    if (!key || seen.has(key)) continue;
    seen.add(key);
    const normCover = item.coverUrl?.trim().toLowerCase() ?? "";
    if (normCover && seenCovers.has(normCover)) continue;
    if (normCover) seenCovers.add(normCover);
    out.push({
      title: item.title,
      coverUrl: item.coverUrl ?? null,
      ...(item.catalogId ? { catalogId: item.catalogId } : {}),
    });
    if (out.length >= cap) break;
  }
  return out;
}

/**
 * Returns descriptive errors for internal contradictions inside a WrappedData
 * payload (e.g. newGamesTried > gamesPlayed, month sum != total hours,
 * tier counts != total trophies).
 */
export function findWrappedContractErrors(
  data: WrappedData,
  options: { strictSums?: boolean } = {},
): string[] {
  const strictSums = options.strictSums ?? true;
  const errors: string[] = [];

  if (data.totals.hours < 0 || data.totals.gamesPlayed < 0) {
    errors.push("Totals cannot contain negative numbers.");
  }
  if (data.totals.newGamesTried !== null) {
    if (data.totals.newGamesTried < 0) {
      errors.push("Totals cannot contain negative numbers.");
    }
    if (data.totals.newGamesTried > data.totals.gamesPlayed) {
      errors.push(
        `newGamesTried (${data.totals.newGamesTried}) cannot exceed gamesPlayed (${data.totals.gamesPlayed}).`,
      );
    }
  }
  if (data.totals.gamesPlayed < data.topGames.length) {
    errors.push(
      `gamesPlayed (${data.totals.gamesPlayed}) cannot be less than topGames (${data.topGames.length}).`,
    );
  }

  const topSeen = new Set<string>();
  for (const game of data.topGames) {
    const key = game.title.trim().toLowerCase();
    if (!key) {
      errors.push(`topGames rank ${game.rank} has an empty title.`);
    } else if (topSeen.has(key)) {
      errors.push(`Duplicate game "${game.title}" in topGames.`);
    } else {
      topSeen.add(key);
    }
  }

  if (data.mosaicGames && data.mosaicGames.length > 0) {
    const mosaicSeen = new Set<string>();
    for (const item of data.mosaicGames) {
      const key = item.title.trim().toLowerCase();
      if (!key) {
        errors.push("mosaicGames contains an empty title.");
      } else if (mosaicSeen.has(key)) {
        errors.push(`Duplicate game "${item.title}" in mosaicGames.`);
      } else {
        mosaicSeen.add(key);
      }
    }
    const maxMosaic = Math.min(15, data.totals.gamesPlayed);
    if (data.mosaicGames.length > maxMosaic) {
      errors.push(
        `mosaicGames (${data.mosaicGames.length}) exceeds min(15, gamesPlayed) (${maxMosaic}).`,
      );
    }
  }

  if (data.months.length > 0) {
    const monthHoursSum = data.months.reduce((s, m) => s + m.hours, 0);
    if (strictSums && monthHoursSum !== data.totals.hours) {
      errors.push(
        `Sum of month hours (${monthHoursSum}) does not equal totals.hours (${data.totals.hours}).`,
      );
    }
    if (strictSums && data.months.length === 12 && data.totals.gamesPlayed >= 12) {
      const distinctMonths = new Set(
        data.months.map((m) => m.topGame.title.trim().toLowerCase()).filter(Boolean),
      );
      if (distinctMonths.size < 12) {
        errors.push(
          `Expected 12 distinct month top games when gamesPlayed >= 12, got ${distinctMonths.size}.`,
        );
      }
    }
  }

  if (data.rhythm.weekdayHours.length !== 7) {
    errors.push(`Expected 7 weekdayHours values, got ${data.rhythm.weekdayHours.length}.`);
  } else if (strictSums) {
    const weekdaySum = data.rhythm.weekdayHours.reduce((s, h) => s + h, 0);
    if (Math.abs(weekdaySum - data.totals.hours) > 2) {
      errors.push(
        `Sum of weekdayHours (${weekdaySum}) differs from totals.hours (${data.totals.hours}) by more than 2h.`,
      );
    }
  }

  if (data.trophies && data.trophies.available) {
    const { tiers, total } = data.trophies;
    const tierSum = tiers.platinum + tiers.gold + tiers.silver + tiers.bronze;
    if (tierSum !== total) {
      errors.push(`Trophy tier sum (${tierSum}) does not equal trophies.total (${total}).`);
    }
    let mTotal = 0;
    let mp = 0;
    let mg = 0;
    let ms = 0;
    let mb = 0;
    let hasMonthTrophies = false;
    for (const m of data.months) {
      if (!m.trophies) continue;
      hasMonthTrophies = true;
      const mt = m.trophies;
      const subSum = mt.platinum + mt.gold + mt.silver + mt.bronze;
      if (subSum !== mt.total) {
        errors.push(
          `Month ${m.month} trophy tier sum (${subSum}) does not equal month total (${mt.total}).`,
        );
      }
      mTotal += mt.total;
      mp += mt.platinum;
      mg += mt.gold;
      ms += mt.silver;
      mb += mt.bronze;
    }
    if (strictSums && hasMonthTrophies) {
      if (mTotal !== total || mp !== tiers.platinum || mg !== tiers.gold || ms !== tiers.silver || mb !== tiers.bronze) {
        errors.push(
          `Sum of monthly trophy counts (${mTotal}) does not match annual trophies.total (${total}).`,
        );
      }
    }
  }

  return errors;
}

export function assertValidWrappedContract(
  data: WrappedData,
  options: { strictSums?: boolean } = {},
): void {
  const errors = findWrappedContractErrors(data, options);
  if (errors.length > 0) {
    throw new Error(`Invalid Wrapped contract:\n- ${errors.join("\n- ")}`);
  }
}
