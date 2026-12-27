import fixtureReal2026 from "../../shared/wrapped/fixture-2026.json" with { type: "json" };
import fixtureTrophiesPreview from "../../shared/wrapped/fixture-2026-trophies-preview.json" with { type: "json" };
import {
  type WrappedData,
  type WrappedTrophyTier,
} from "./wrapped-derived.ts";

function asInt(val: unknown, fallback = 0): number {
  return typeof val === "number" && Number.isFinite(val) ? Math.round(val) : fallback;
}

function asNullableInt(val: unknown): number | null {
  return typeof val === "number" && Number.isFinite(val) ? Math.round(val) : null;
}

function asNullableNum(val: unknown): number | null {
  return typeof val === "number" && Number.isFinite(val) ? val : null;
}

function asStr(val: unknown, fallback = ""): string {
  return typeof val === "string" ? val : fallback;
}

function asTier(val: unknown): WrappedTrophyTier {
  if (val === "platinum" || val === "gold" || val === "silver" || val === "bronze") {
    return val;
  }
  return "bronze";
}

export function parseWrappedFixture(raw: unknown): WrappedData {
  if (!raw || typeof raw !== "object") {
    throw new Error("Invalid wrapped payload");
  }
  const obj = raw as Record<string, unknown>;
  const profileObj = (obj.profile as Record<string, unknown>) ?? {};
  const totalsObj = (obj.totals as Record<string, unknown>) ?? {};
  const rhythmObj = (obj.rhythm as Record<string, unknown>) ?? {};
  const biggestObj = (rhythmObj.biggestDay as Record<string, unknown>) ?? {};
  const returnedObj = (rhythmObj.mostReturnedGame as Record<string, unknown>) ?? {};
  const themeObj = (obj.yearTheme as Record<string, unknown>) ?? {};

  const topGamesRaw = Array.isArray(obj.topGames) ? obj.topGames.slice(0, 5) : [];
  const mosaicGamesRaw = Array.isArray(obj.mosaicGames) ? obj.mosaicGames.slice(0, 15) : [];
  const genresRaw = Array.isArray(obj.genres) ? obj.genres.slice(0, 4) : [];
  const monthsRaw = Array.isArray(obj.months) ? obj.months : [];
  const hallRaw = Array.isArray(obj.hallOfFame) ? obj.hallOfFame : [];
  const weekdaysRaw = Array.isArray(rhythmObj.weekdayHours) ? rhythmObj.weekdayHours : [];
  const weekdayHours = Array.from({ length: 7 }, (_, i) => asInt(weekdaysRaw[i], 0));

  const rawTrophies = obj.trophies;
  let trophies: WrappedData["trophies"] = null;
  if (rawTrophies && typeof rawTrophies === "object") {
    const tObj = rawTrophies as Record<string, unknown>;
    const tiersObj = (tObj.tiers as Record<string, unknown>) ?? {};
    const rawHighlights = tObj.highlights;
    const highlights = Array.isArray(rawHighlights)
      ? rawHighlights.map((m) => {
          const rec = (m as Record<string, unknown>) ?? {};
          return {
            game: asStr(rec.game),
            coverUrl:
              typeof rec.coverUrl === "string" && rec.coverUrl ? rec.coverUrl : null,
            tier: asTier(rec.tier),
            title: asStr(rec.title),
            desc: asStr(rec.desc),
            ...(typeof rec.date === "string" && rec.date ? { date: rec.date } : {}),
          };
        })
      : null;
    trophies = {
      available: Boolean(tObj.available),
      hasEarnDates: Boolean(tObj.hasEarnDates),
      total: asInt(tObj.total),
      level: asNullableInt(tObj.level),
      growthPct: asNullableNum(tObj.growthPct),
      tiers: {
        platinum: asInt(tiersObj.platinum),
        gold: asInt(tiersObj.gold),
        silver: asInt(tiersObj.silver),
        bronze: asInt(tiersObj.bronze),
      },
      highlights,
      biggestHaulGame: asStr(tObj.biggestHaulGame),
    };
  }

  const rawGlitch = asInt(themeObj.glitchPattern, 0);
  const glitchPattern = (rawGlitch === 1 || rawGlitch === 2 ? rawGlitch : 0) as 0 | 1 | 2;
  const orderRaw = Array.isArray(themeObj.accentOrder) ? themeObj.accentOrder : [0, 1, 2];

  const rawStatus =
    obj.status === "so_far" || obj.status === "provisional" || obj.status === "locked"
      ? obj.status
      : null;

  return {
    schema: asInt(obj.schema, 1),
    year: asInt(obj.year, 2026),
    ...(typeof obj.themeId === "string" && obj.themeId.trim()
      ? { themeId: obj.themeId.trim() }
      : {}),
    ...(typeof obj.title === "string" && obj.title.trim()
      ? { title: obj.title.trim() }
      : {}),
    ...(rawStatus ? { status: rawStatus } : {}),
    ...(typeof obj.availableAt === "string" && obj.availableAt.trim()
      ? { availableAt: obj.availableAt.trim() }
      : {}),
    profile: {
      name: asStr(profileObj.name, "Player"),
      joinedYear: asNullableInt(profileObj.joinedYear),
      avatarAsset: asStr(profileObj.avatarAsset, "/avatars/avatar_14.png"),
    },
    totals: {
      hours: asInt(totalsObj.hours),
      gamesPlayed: asInt(totalsObj.gamesPlayed),
      newGamesTried: asNullableInt(totalsObj.newGamesTried),
      ...(totalsObj.avgHoursPerActiveDay !== undefined
        ? { avgHoursPerActiveDay: asNullableNum(totalsObj.avgHoursPerActiveDay) }
        : {}),
    },
    topGames: topGamesRaw.map((item, idx) => {
      const g = (item as Record<string, unknown>) ?? {};
      return {
        rank: asInt(g.rank, idx + 1),
        title: asStr(g.title),
        hours: asInt(g.hours),
        pctOfTotal: asInt(g.pctOfTotal),
        sessions: asNullableInt(g.sessions),
        coverUrl: typeof g.coverUrl === "string" && g.coverUrl ? g.coverUrl : null,
        trophies: asNullableInt(g.trophies),
        ...(typeof g.catalogId === "string" && g.catalogId
          ? { catalogId: g.catalogId }
          : {}),
      };
    }),
    mosaicGames: mosaicGamesRaw.map((item) => {
      const g = (item as Record<string, unknown>) ?? {};
      return {
        title: asStr(g.title),
        coverUrl: typeof g.coverUrl === "string" && g.coverUrl ? g.coverUrl : null,
        ...(typeof g.catalogId === "string" && g.catalogId
          ? { catalogId: g.catalogId }
          : {}),
      };
    }),
    genres: genresRaw.map((item) => {
      const g = (item as Record<string, unknown>) ?? {};
      return {
        name: asStr(g.name),
        pct: asInt(g.pct),
        topGameCover:
          typeof g.topGameCover === "string" && g.topGameCover ? g.topGameCover : null,
      };
    }),
    rhythm: {
      daysPlayed: asInt(rhythmObj.daysPlayed),
      longestStreak: asInt(rhythmObj.longestStreak),
      weekdayHours,
      biggestDay: {
        date: asStr(biggestObj.date),
        hours: asInt(biggestObj.hours),
        game: asStr(biggestObj.game),
      },
      mostReturnedGame: {
        title: asStr(returnedObj.title),
        daysPlayed: asInt(returnedObj.daysPlayed),
      },
    },
    months: monthsRaw.map((item, idx) => {
      const m = (item as Record<string, unknown>) ?? {};
      const topObj = (m.topGame as Record<string, unknown>) ?? {};
      const tObj = m.trophies;
      return {
        month: asInt(m.month, idx + 1),
        hours: asInt(m.hours),
        gamesPlayed: asInt(m.gamesPlayed),
        topGame: {
          title: asStr(topObj.title),
          hours: asInt(topObj.hours),
          coverUrl:
            typeof topObj.coverUrl === "string" && topObj.coverUrl
              ? topObj.coverUrl
              : null,
        },
        trophies:
          tObj && typeof tObj === "object"
            ? {
                total: asInt((tObj as Record<string, unknown>).total),
                platinum: asInt((tObj as Record<string, unknown>).platinum),
                gold: asInt((tObj as Record<string, unknown>).gold),
                silver: asInt((tObj as Record<string, unknown>).silver),
                bronze: asInt((tObj as Record<string, unknown>).bronze),
              }
            : null,
      };
    }),
    hallOfFame: hallRaw.map((item) => {
      const h = (item as Record<string, unknown>) ?? {};
      return {
        year: asInt(h.year),
        title: asStr(h.title),
        coverUrl: typeof h.coverUrl === "string" && h.coverUrl ? h.coverUrl : null,
        ...(asNullableInt(h.hours) !== null ? { hours: asNullableInt(h.hours) } : {}),
        ...(typeof h.themeId === "string" && h.themeId.trim()
          ? { themeId: h.themeId.trim() }
          : {}),
      };
    }),
    trophies,
    yearTheme: {
      ...(typeof themeObj.word === "string" && themeObj.word.trim()
        ? { word: themeObj.word.trim() }
        : {}),
      glitchPattern,
      accentOrder: [
        asInt(orderRaw[0], 0),
        asInt(orderRaw[1], 1),
        asInt(orderRaw[2], 2),
      ],
    },
  };
}

export type WrappedFixtureVariant =
  | "live"
  | "real-2026"
  | "trophies-preview"
  | "empty"
  | "error";

export const WRAPPED_FIXTURES = {
  real2026: parseWrappedFixture(fixtureReal2026),
  trophiesPreview: parseWrappedFixture(fixtureTrophiesPreview),
} as const;

export type WrappedClientYearSummary = {
  year: number;
  themeId: string;
  status: "so_far" | "provisional" | "locked";
  title: string;
  topGameTitle: string;
  coverUrl: string | null;
  hours: number;
  showOnStats: boolean;
};

export type WrappedEnvelope = {
  status: "not_ready" | "so_far" | "provisional" | "locked" | "empty";
  year: number;
  title: string | null;
  themeId: string;
  snapshotStatus: "provisional" | "locked" | null;
  availableAt: string;
  timeZone: string;
  showOnStats: boolean;
  statsYear: number | null;
  nextAvailableLabel: string;
  availableYears: WrappedClientYearSummary[];
  data: WrappedData | null;
};

export async function fetchWrappedEnvelope(
  year?: number | null,
  signal?: AbortSignal,
): Promise<WrappedEnvelope> {
  const qs = new URLSearchParams();
  if (year && Number.isInteger(year)) qs.set("year", String(year));
  const query = qs.toString();
  const res = await fetch(`/api/wrapped${query ? `?${query}` : ""}`, {
    signal,
    headers: { Accept: "application/json" },
  });
  if (!res.ok) {
    throw new Error(`Wrap-Up request failed (HTTP ${res.status})`);
  }
  const json = (await res.json()) as Record<string, unknown>;
  if (!("status" in json) || ("totals" in json && !("data" in json))) {
    const parsed = parseWrappedFixture(json);
    return {
      status: "locked",
      year: parsed.year,
      title: parsed.title ?? `Your ${parsed.year} Wrapped`,
      themeId: parsed.themeId ?? `wrap-${parsed.year}`,
      snapshotStatus: "locked",
      availableAt: parsed.availableAt ?? `${parsed.year}-12-15`,
      timeZone: "Asia/Kolkata",
      showOnStats: false,
      statsYear: null,
      nextAvailableLabel: "Arrives 15 December",
      availableYears: [],
      data: parsed,
    };
  }
  const yearsRaw = Array.isArray(json.availableYears) ? json.availableYears : [];
  const availableYears: WrappedClientYearSummary[] = yearsRaw.map((item) => {
    const r = (item as Record<string, unknown>) ?? {};
    const y = asInt(r.year);
    const st =
      r.status === "so_far" || r.status === "provisional" || r.status === "locked"
        ? r.status
        : "locked";
    return {
      year: y,
      themeId: asStr(r.themeId, `wrap-${y}`),
      status: st,
      title: asStr(r.title, st === "so_far" ? `${y} so far` : `Your ${y} Wrapped`),
      topGameTitle: asStr(r.topGameTitle),
      coverUrl: typeof r.coverUrl === "string" && r.coverUrl ? r.coverUrl : null,
      hours: asInt(r.hours),
      showOnStats: Boolean(r.showOnStats),
    };
  });
  const status =
    json.status === "not_ready" ||
    json.status === "so_far" ||
    json.status === "provisional" ||
    json.status === "locked" ||
    json.status === "empty"
      ? json.status
      : "empty";
  const yr = asInt(json.year, new Date().getFullYear());
  return {
    status,
    year: yr,
    title: typeof json.title === "string" && json.title.trim() ? json.title.trim() : null,
    themeId: asStr(json.themeId, `wrap-${yr}`),
    snapshotStatus:
      json.snapshotStatus === "provisional" || json.snapshotStatus === "locked"
        ? json.snapshotStatus
        : null,
    availableAt: asStr(json.availableAt, `${yr}-12-15`),
    timeZone: asStr(json.timeZone, "Asia/Kolkata"),
    showOnStats: Boolean(json.showOnStats),
    statsYear: asNullableInt(json.statsYear),
    nextAvailableLabel: asStr(json.nextAvailableLabel, "Arrives 15 December"),
    availableYears,
    data: json.data ? parseWrappedFixture(json.data) : null,
  };
}

export async function fetchLiveWrapped(
  year?: number,
  signal?: AbortSignal,
): Promise<WrappedData> {
  const env = await fetchWrappedEnvelope(year, signal);
  if (!env.data) {
    throw new Error(
      env.status === "not_ready"
        ? `Your ${env.year} Wrapped arrives ${env.availableAt}`
        : `No play data found for ${env.year}.`,
    );
  }
  return env.data;
}

export async function loadWrappedFixture(
  variant: WrappedFixtureVariant = "real-2026",
): Promise<WrappedData> {
  if (variant === "live") {
    return fetchLiveWrapped(2026);
  }
  if (variant === "error") {
    throw new Error("Simulated Wrapped data load failure");
  }
  if (variant === "empty") {
    return {
      ...WRAPPED_FIXTURES.real2026,
      totals: { hours: 0, gamesPlayed: 0, newGamesTried: 0, avgHoursPerActiveDay: 0 },
      topGames: [],
    };
  }
  if (variant === "trophies-preview") {
    return WRAPPED_FIXTURES.trophiesPreview;
  }
  return WRAPPED_FIXTURES.real2026;
}
