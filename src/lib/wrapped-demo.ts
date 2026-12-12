import fixtureWithTrophies from "../../shared/wrapped/fixture-2026.json" with { type: "json" };
import fixtureNoTrophies from "../../shared/wrapped/fixture-2026-no-trophies.json" with { type: "json" };
import {
  type WrappedData,
  type WrappedTrophyTier,
} from "./wrapped-derived.ts";

function asInt(val: unknown, fallback = 0): number {
  return typeof val === "number" && Number.isFinite(val) ? Math.round(val) : fallback;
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
      total: asInt(tObj.total),
      level: asInt(tObj.level),
      growthPct: asInt(tObj.growthPct),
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

  return {
    schema: asInt(obj.schema, 1),
    year: asInt(obj.year, 2026),
    profile: {
      name: asStr(profileObj.name, "Player"),
      joinedYear:
        typeof profileObj.joinedYear === "number" ? asInt(profileObj.joinedYear) : null,
      avatarAsset: asStr(profileObj.avatarAsset, "/avatars/avatar_6.png"),
    },
    totals: {
      hours: asInt(totalsObj.hours),
      gamesPlayed: asInt(totalsObj.gamesPlayed),
      newGamesTried: asInt(totalsObj.newGamesTried),
    },
    topGames: topGamesRaw.map((item, idx) => {
      const g = (item as Record<string, unknown>) ?? {};
      return {
        rank: asInt(g.rank, idx + 1),
        title: asStr(g.title),
        hours: asInt(g.hours),
        pctOfTotal: asInt(g.pctOfTotal),
        sessions: asInt(g.sessions),
        coverUrl: typeof g.coverUrl === "string" && g.coverUrl ? g.coverUrl : null,
        trophies: typeof g.trophies === "number" ? asInt(g.trophies) : null,
      };
    }),
    mosaicGames: mosaicGamesRaw.map((item) => {
      const g = (item as Record<string, unknown>) ?? {};
      return {
        title: asStr(g.title),
        coverUrl: typeof g.coverUrl === "string" && g.coverUrl ? g.coverUrl : null,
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
  | "with-trophies"
  | "no-trophies"
  | "empty"
  | "error";

export const WRAPPED_FIXTURES = {
  withTrophies: parseWrappedFixture(fixtureWithTrophies),
  noTrophies: parseWrappedFixture(fixtureNoTrophies),
} as const;

export async function fetchLiveWrapped(
  year = 2026,
  signal?: AbortSignal,
): Promise<WrappedData> {
  const res = await fetch(`/api/wrapped?year=${year}`, {
    signal,
    headers: { Accept: "application/json" },
  });
  if (!res.ok) {
    throw new Error(`Wrap-Up request failed (HTTP ${res.status})`);
  }
  const json = (await res.json()) as unknown;
  return parseWrappedFixture(json);
}

export async function loadWrappedFixture(
  variant: WrappedFixtureVariant = "with-trophies",
): Promise<WrappedData> {
  if (variant === "live") {
    return fetchLiveWrapped(2026);
  }
  if (variant === "error") {
    throw new Error("Simulated Wrapped data load failure");
  }
  if (variant === "empty") {
    return {
      ...WRAPPED_FIXTURES.noTrophies,
      totals: { hours: 0, gamesPlayed: 0, newGamesTried: 0 },
      topGames: [],
    };
  }
  if (variant === "no-trophies") {
    return WRAPPED_FIXTURES.noTrophies;
  }
  return WRAPPED_FIXTURES.withTrophies;
}
