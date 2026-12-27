import type { Sql } from "./db.ts";
import { ensureLibraryArtwork } from "./library-artwork.server.ts";
import {
  computeSharePct,
  type WrappedData,
  type WrappedHallEntry,
  type WrappedMonthSummary,
  type WrappedTopGame,
  type WrappedTrophyHighlight,
} from "./wrapped-derived.ts";

export type RawTrophyHighlightCandidate = {
  game: string;
  coverUrl: string | null;
  tier: string | null;
  title: string | null;
  desc: string | null;
  playRankScore?: number;
  date?: string | null;
};

/**
 * Server-side trophy highlight selection for Wrap-Up.
 *
 * SaveState does not record historical per-user earn timestamps, so highlights
 * intentionally omit earn dates and sequential milestone numbers.
 *
 * Selection policy:
 * 1. Keep only earned trophies that belong to Platinum or Gold tiers and have
 *    a visible title.
 * 2. Sort Platinums first, then Gold trophies; break ties within the same tier
 *    by game playtime/rank score (descending) and title.
 * 3. De-duplicate by normalized game title so a single game never takes
 *    multiple highlight slots.
 * 4. Cap at 8 highlights and preserve resolved cover artwork URLs.
 */
export function selectTrophyHighlights(
  candidates: readonly RawTrophyHighlightCandidate[],
): WrappedTrophyHighlight[] {
  const tierWeight = (tier: string | null): number => {
    if (tier === "platinum") return 0;
    if (tier === "gold") return 1;
    return 99;
  };

  const eligible = candidates
    .filter((c) => tierWeight(c.tier) < 99 && Boolean(c.title?.trim()))
    .sort((a, b) => {
      const tw = tierWeight(a.tier) - tierWeight(b.tier);
      if (tw !== 0) return tw;
      const scoreDiff = (b.playRankScore ?? 0) - (a.playRankScore ?? 0);
      if (scoreDiff !== 0) return scoreDiff;
      return a.game.localeCompare(b.game);
    });

  const seenGames = new Set<string>();
  const seenKeys = new Set<string>();
  const out: WrappedTrophyHighlight[] = [];
  const pushItem = (item: RawTrophyHighlightCandidate, dedupeKey: string) => {
    seenKeys.add(dedupeKey);
    out.push({
      game: item.game,
      coverUrl: item.coverUrl || null,
      tier: item.tier === "platinum" ? "platinum" : "gold",
      title: item.title!.trim(),
      desc: item.desc?.trim() || "Standout earned trophy.",
      ...(item.date ? { date: item.date } : {}),
    });
  };
  for (const item of eligible) {
    const key = item.game.toLowerCase().replace(/[^a-z0-9]+/g, "");
    const titleKey = `${key}:${item.title!.trim().toLowerCase()}`;
    if (!key || seenGames.has(key)) continue;
    seenGames.add(key);
    pushItem(item, titleKey);
    if (out.length >= 8) break;
  }
  // If fewer than 5 distinct games earned platinum/gold, backfill additional
  // unique platinum/gold trophies so the highlights carousel isn't sparse.
  if (out.length < 5) {
    for (const item of eligible) {
      const key = item.game.toLowerCase().replace(/[^a-z0-9]+/g, "");
      const titleKey = `${key}:${item.title!.trim().toLowerCase()}`;
      if (!key || seenKeys.has(titleKey)) continue;
      pushItem(item, titleKey);
      if (out.length >= 5) break;
    }
  }
  return out;
}

/** Longest consecutive active-day streak across sorted YYYY-MM-DD dates. */
export function computeLongestStreak(dates: readonly string[]): number {
  const unique = [...new Set(dates.filter((d) => /^\d{4}-\d{2}-\d{2}$/.test(d)))].sort();
  if (unique.length === 0) return 0;
  let best = 1;
  let current = 1;
  for (let i = 1; i < unique.length; i += 1) {
    const prev = Date.parse(`${unique[i - 1]}T00:00:00Z`);
    const next = Date.parse(`${unique[i]}T00:00:00Z`);
    const diffDays = Math.round((next - prev) / 86_400_000);
    if (diffDays === 1) {
      current += 1;
      if (current > best) best = current;
    } else if (diffDays > 1) {
      current = 1;
    }
  }
  return best;
}

type YearGameRow = {
  titleId: string;
  titleName: string;
  seconds: number | string;
  sessions: number | string;
  catalogId: string | null;
  coverUrl: string | null;
  headerUrl: string | null;
  genres: unknown;
};

type DailyRow = {
  date: string;
  titleId: string;
  titleName: string;
  seconds: number | string;
  catalogId: string | null;
  coverUrl: string | null;
  headerUrl: string | null;
};

type PriorChampRow = {
  yr: number | string;
  titleName: string;
  seconds: number | string;
  catalogId: string | null;
  coverUrl: string | null;
};

function parseStringList(value: unknown): string[] {
  if (Array.isArray(value)) {
    return value.filter((item): item is string => typeof item === "string" && Boolean(item.trim()));
  }
  return [];
}

function platformExpression(): string {
  return `case
    when e.title_id like 'PPSA%' then 'ps5'
    when e.title_id like 'CUSA%' then 'ps4'
    else ''
  end`;
}

function istDateSql(col: string): string {
  return `case
    when ${col} ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}[T ]'
      then to_char((${col}::timestamptz at time zone 'Asia/Kolkata'), 'YYYY-MM-DD')
    when ${col} ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
      then ${col}
    else null
  end`;
}

export async function buildWrappedForUser(
  sql: Sql,
  userId: string,
  year = 2026,
): Promise<WrappedData> {
  const yearPrefix = `${year}-`;
  const platform = platformExpression();
  const istDate = istDateSql("e.created_date");

  const userRows = await sql.query<{
    name: string | null;
    image: string | null;
    createdAt: string | null;
  }>(
    `select name, image, "createdAt"::text as "createdAt"
       from "user"
      where id = $1
      limit 1`,
    [userId],
  );
  const userRow = userRows[0];
  const joinedYear = userRow?.createdAt
    ? Number(userRow.createdAt.slice(0, 4)) || null
    : null;

  const yearGamesRaw = await sql.query<YearGameRow>(
    `select e.title_id as "titleId",
            max(t.name) as "titleName",
            sum(e.total_fg_time)::bigint as seconds,
            count(*)::bigint as sessions,
            max(lib.catalog_id) as "catalogId",
            max(lib.cover_url) as "coverUrl",
            max(lib.header_url) as "headerUrl",
            max(lib.genres::text) as genres
       from ps5_activity_events e
       join lateral (
         select t.name
           from playstation_titles t
          where t.platform = ${platform}
            and t.title_id = e.title_id
            and t.is_game = true
          order by case t.region
            when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
            when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6 end
          limit 1
       ) t on true
       left join lateral (
         select ge.catalog_id, ge.cover_url, ge.header_url, ge.genres
           from game_entries ge
          where ge.user_id = $1
            and regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
                regexp_replace(lower(t.name), '[^a-z0-9]+', '', 'g')
          order by ge.updated_at desc
          limit 1
       ) lib on true
      where e.user_id = $1
        and substr(${istDate}, 1, 5) = $2
      group by e.title_id
      order by sum(e.total_fg_time) desc`,
    [userId, yearPrefix],
  );

  // Backfill missing artwork through the existing catalog/library cache.
  const artByCatalog = new Map<string, string | null>();
  for (const row of yearGamesRaw.slice(0, 15)) {
    if (!row.catalogId) continue;
    if (row.coverUrl) {
      artByCatalog.set(row.catalogId, row.coverUrl);
      continue;
    }
    const art = await ensureLibraryArtwork(sql, userId, row.catalogId, {
      coverUrl: row.coverUrl,
      headerUrl: row.headerUrl,
    });
    artByCatalog.set(row.catalogId, art.coverUrl || art.headerUrl || null);
  }

  const resolvedGames = yearGamesRaw.map((g) => ({
    titleId: g.titleId,
    titleName: g.titleName,
    seconds: Number(g.seconds),
    sessions: Number(g.sessions),
    catalogId: g.catalogId,
    coverUrl:
      g.coverUrl ||
      (g.catalogId ? artByCatalog.get(g.catalogId) ?? null : null) ||
      g.headerUrl ||
      null,
    genres:
      typeof g.genres === "string"
        ? parseStringList(
            (() => {
              try {
                return JSON.parse(g.genres);
              } catch {
                return [];
              }
            })(),
          )
        : parseStringList(g.genres),
  }));

  const totalHours = Math.round(
    resolvedGames.reduce((sum, g) => sum + g.seconds, 0) / 3600,
  );
  // Count distinct normalized titles with positive play time, and build a
  // duplicate-free 15-card mosaic (skipping repeated cover art from remasters/editions).
  const seenPlayedTitles = new Set<string>();
  const seenMosaicCovers = new Set<string>();
  const mosaicGames: Array<{ title: string; coverUrl: string | null; catalogId?: string | null }> = [];
  for (const g of resolvedGames) {
    if (g.seconds <= 0) continue;
    const key = g.titleName.toLowerCase().replace(/[^a-z0-9]+/g, "");
    if (!key || seenPlayedTitles.has(key)) continue;
    seenPlayedTitles.add(key);
    const normCover = g.coverUrl?.trim().toLowerCase() || "";
    if (normCover && seenMosaicCovers.has(normCover)) continue;
    if (normCover) seenMosaicCovers.add(normCover);
    if (mosaicGames.length < 15) {
      mosaicGames.push({
        title: g.titleName,
        coverUrl: g.coverUrl,
        ...(g.catalogId ? { catalogId: g.catalogId } : {}),
      });
    }
  }
  const gamesPlayed = seenPlayedTitles.size;

  // Count only games with an explicit started_at in the target year.
  // Never fall back to created_at (library-add date) so we never estimate.
  const newGameRows = await sql.query<{ count: number | string }>(
    `select count(*)::bigint as count
       from game_entries ge
      where ge.user_id = $1
        and ge.started_at is not null
        and substr(ge.started_at::text, 1, 5) = $2`,
    [userId, yearPrefix],
  );
  const newGamesCount = Number(newGameRows[0]?.count ?? 0);
  const newGamesTried = newGamesCount > 0 ? Math.min(gamesPlayed, newGamesCount) : null;

  const dailyRows = await sql.query<DailyRow>(
    `select ${istDate} as date,
            e.title_id as "titleId",
            max(t.name) as "titleName",
            sum(e.total_fg_time)::bigint as seconds,
            max(lib.catalog_id) as "catalogId",
            max(lib.cover_url) as "coverUrl",
            max(lib.header_url) as "headerUrl"
       from ps5_activity_events e
       join lateral (
         select t.name
           from playstation_titles t
          where t.platform = ${platform}
            and t.title_id = e.title_id
            and t.is_game = true
          order by case t.region
            when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
            when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6 end
          limit 1
       ) t on true
       left join lateral (
         select ge.catalog_id, ge.cover_url, ge.header_url
           from game_entries ge
          where ge.user_id = $1
            and regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
                regexp_replace(lower(t.name), '[^a-z0-9]+', '', 'g')
          order by ge.updated_at desc
          limit 1
       ) lib on true
      where e.user_id = $1
        and substr(${istDate}, 1, 5) = $2
      group by ${istDate}, e.title_id`,
    [userId, yearPrefix],
  );

  // Build daily totals, weekday hours (Mon=0..Sun=6), and month buckets.
  const dayTotals = new Map<string, { seconds: number; topGame: string; topSeconds: number }>();
  const weekdaySec = [0, 0, 0, 0, 0, 0, 0];
  const gameDays = new Map<string, { title: string; days: Set<string> }>();
  const monthBuckets = Array.from({ length: 12 }, (_, idx) => ({
    month: idx + 1,
    seconds: 0,
    games: new Set<string>(),
    perGame: new Map<string, { title: string; seconds: number; coverUrl: string | null }>(),
  }));

  for (const row of dailyRows) {
    const sec = Number(row.seconds);
    const dt = new Date(`${row.date}T12:00:00Z`);
    if (!Number.isNaN(dt.getTime())) {
      const wd = (dt.getUTCDay() + 6) % 7;
      weekdaySec[wd] = (weekdaySec[wd] ?? 0) + sec;
    }

    const dayEntry = dayTotals.get(row.date) ?? {
      seconds: 0,
      topGame: row.titleName,
      topSeconds: -1,
    };
    dayEntry.seconds += sec;
    if (sec > dayEntry.topSeconds) {
      dayEntry.topSeconds = sec;
      dayEntry.topGame = row.titleName;
    }
    dayTotals.set(row.date, dayEntry);

    const gDay = gameDays.get(row.titleId) ?? { title: row.titleName, days: new Set<string>() };
    gDay.days.add(row.date);
    gameDays.set(row.titleId, gDay);

    const monthIdx = Number(row.date.slice(5, 7)) - 1;
    const mb = monthBuckets[monthIdx];
    if (mb) {
      mb.seconds += sec;
      mb.games.add(row.titleId);
      const existing = mb.perGame.get(row.titleId) ?? {
        title: row.titleName,
        seconds: 0,
        coverUrl:
          row.coverUrl ||
          (row.catalogId ? artByCatalog.get(row.catalogId) ?? null : null) ||
          row.headerUrl ||
          null,
      };
      existing.seconds += sec;
      mb.perGame.set(row.titleId, existing);
    }
  }

  let biggestDate = `${year}-01-01`;
  let biggestSec = 0;
  let biggestGame = resolvedGames[0]?.titleName ?? "SaveState";
  for (const [date, info] of dayTotals.entries()) {
    if (info.seconds > biggestSec) {
      biggestSec = info.seconds;
      biggestDate = date;
      biggestGame = info.topGame;
    }
  }

  let mostReturnedTitle = resolvedGames[0]?.titleName ?? "SaveState";
  let mostReturnedDays = 0;
  for (const entry of gameDays.values()) {
    if (entry.days.size > mostReturnedDays) {
      mostReturnedDays = entry.days.size;
      mostReturnedTitle = entry.title;
    }
  }

  const months: WrappedMonthSummary[] = monthBuckets
    .filter((mb) => mb.seconds > 0)
    .map((mb) => {
      let top = { title: resolvedGames[0]?.titleName ?? "", seconds: 0, coverUrl: null as string | null };
      for (const g of mb.perGame.values()) {
        if (g.seconds > top.seconds) top = g;
      }
      return {
        month: mb.month,
        hours: Math.max(1, Math.round(mb.seconds / 3600)),
        gamesPlayed: mb.games.size,
        topGame: {
          title: top.title,
          hours: Math.max(1, Math.round(top.seconds / 3600)),
          coverUrl: top.coverUrl,
        },
        trophies: null,
      };
    });

  // Top genres weighted by playtime; pick distinct covers across rows when available.
  const genreWeights = new Map<string, number>();
  const genreCandidates = new Map<string, Array<{ coverUrl: string; seconds: number }>>();
  for (const g of resolvedGames) {
    for (const genre of g.genres) {
      genreWeights.set(genre, (genreWeights.get(genre) ?? 0) + g.seconds);
      if (g.coverUrl) {
        const list = genreCandidates.get(genre) ?? [];
        list.push({ coverUrl: g.coverUrl, seconds: g.seconds });
        genreCandidates.set(genre, list);
      }
    }
  }
  const genreSum = [...genreWeights.values()].reduce((s, v) => s + v, 0);
  const usedGenreCovers = new Set<string>();
  const genres = [...genreWeights.entries()]
    .sort((a, b) => b[1] - a[1])
    .slice(0, 4)
    .map(([name, w]) => {
      const cands = (genreCandidates.get(name) ?? []).sort((a, b) => b.seconds - a.seconds);
      const distinct = cands.find((c) => !usedGenreCovers.has(c.coverUrl)) ?? cands[0] ?? null;
      if (distinct) usedGenreCovers.add(distinct.coverUrl);
      return {
        name,
        pct: genreSum > 0 ? Math.max(1, Math.round((w / genreSum) * 100)) : 0,
        topGameCover: distinct?.coverUrl ?? null,
      };
    });

  // Prior-year Hall of Fame (< year).
  const priorRaw = await sql.query<PriorChampRow>(
    `with per_year_game as (
       select substr(${istDate}, 1, 4)::int as yr,
              max(t.name) as "titleName",
              sum(e.total_fg_time)::bigint as seconds,
              max(lib.catalog_id) as "catalogId",
              max(lib.cover_url) as "coverUrl"
         from ps5_activity_events e
         join lateral (
           select t.name
             from playstation_titles t
            where t.platform = ${platform}
              and t.title_id = e.title_id
              and t.is_game = true
            limit 1
         ) t on true
         left join lateral (
           select ge.catalog_id, ge.cover_url
             from game_entries ge
            where ge.user_id = $1
              and regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
                  regexp_replace(lower(t.name), '[^a-z0-9]+', '', 'g')
            limit 1
         ) lib on true
        where e.user_id = $1
          and substr(${istDate}, 1, 4) ~ '^[0-9]{4}$'
          and substr(${istDate}, 1, 4)::int < $2
        group by 1, e.title_id
     )
     select distinct on (yr) yr, "titleName", seconds, "catalogId", "coverUrl"
       from per_year_game
      order by yr desc, seconds desc`,
    [userId, year],
  );

  const hallOfFame: WrappedHallEntry[] = priorRaw.map((r) => ({
    year: Number(r.yr),
    title: r.titleName,
    coverUrl:
      r.coverUrl ||
      (r.catalogId ? artByCatalog.get(r.catalogId) ?? null : null) ||
      null,
    hours: Math.max(0, Math.round(Number(r.seconds) / 3600)),
    themeId: `wrap-${Number(r.yr)}`,
  }));

  // Only surface trophy slides & per-year trophy totals when per-user earn
  // timestamps (game_trophies.earned_at) exist for the target year.
  const datedTrophyRows = await sql.query<{
    title_id: string;
    trophy_type: string | null;
    trophy_name: string | null;
    trophy_detail: string | null;
    earned_at: string;
    game_title: string | null;
    cover_url: string | null;
  }>(
    `select distinct on (gt.platform, gt.title_id, gt.trophy_id)
            gt.title_id,
            gt.trophy_type,
            gt.trophy_name,
            gt.trophy_detail,
            to_char((gt.earned_at at time zone 'Asia/Kolkata'), 'YYYY-MM-DD') as earned_at,
            ge.title as game_title,
            ge.cover_url as cover_url
       from game_trophies gt
       join catalog_trophy_identities cti
         on cti.platform = gt.platform and cti.title_id = gt.title_id
       join game_entries ge
         on ge.user_id = $1 and ge.catalog_id = cti.catalog_id
      where gt.earned = true
        and gt.earned_at is not null
        and extract(year from (gt.earned_at at time zone 'Asia/Kolkata'))::int = $2
      order by gt.platform, gt.title_id, gt.trophy_id, gt.earned_at desc`,
    [userId, year],
  );

  const trophyCountByTitleId = new Map<string, number>();
  let trophiesBlock: WrappedData["trophies"] = null;

  if (datedTrophyRows.length > 0) {
    let plat = 0;
    let gold = 0;
    let silver = 0;
    let bronze = 0;
    const gameHaul = new Map<string, number>();
    const monthTrophies = new Map<
      number,
      { total: number; platinum: number; gold: number; silver: number; bronze: number }
    >();

    for (const row of datedTrophyRows) {
      trophyCountByTitleId.set(
        row.title_id,
        (trophyCountByTitleId.get(row.title_id) ?? 0) + 1,
      );
      const gLabel = row.game_title || row.title_id;
      gameHaul.set(gLabel, (gameHaul.get(gLabel) ?? 0) + 1);

      const monthIdx = Number(row.earned_at.slice(5, 7));
      const mBucket =
        monthIdx >= 1 && monthIdx <= 12
          ? (monthTrophies.get(monthIdx) ?? {
              total: 0,
              platinum: 0,
              gold: 0,
              silver: 0,
              bronze: 0,
            })
          : null;
      if (mBucket) {
        mBucket.total += 1;
        monthTrophies.set(monthIdx, mBucket);
      }

      if (row.trophy_type === "platinum") {
        plat += 1;
        if (mBucket) mBucket.platinum += 1;
      } else if (row.trophy_type === "gold") {
        gold += 1;
        if (mBucket) mBucket.gold += 1;
      } else if (row.trophy_type === "silver") {
        silver += 1;
        if (mBucket) mBucket.silver += 1;
      } else {
        bronze += 1;
        if (mBucket) mBucket.bronze += 1;
      }
    }

    for (const m of months) {
      const mt = monthTrophies.get(m.month);
      if (mt) m.trophies = mt;
    }

    const biggestHaulGame =
      [...gameHaul.entries()].sort((a, b) => b[1] - a[1])[0]?.[0] ?? "";
    const playScoreByTitle = new Map(
      resolvedGames.map((g, idx) => [g.titleId, resolvedGames.length - idx]),
    );
    const highlights = selectTrophyHighlights(
      datedTrophyRows.map((row) => ({
        game: row.game_title || row.title_id,
        coverUrl: row.cover_url || null,
        tier: row.trophy_type,
        title: row.trophy_name,
        desc: row.trophy_detail,
        date: row.earned_at.slice(0, 10),
        playRankScore: playScoreByTitle.get(row.title_id) ?? 0,
      })),
    );

    trophiesBlock = {
      available: true,
      hasEarnDates: true,
      total: datedTrophyRows.length,
      level: null,
      growthPct: null,
      tiers: { platinum: plat, gold, silver, bronze },
      highlights: highlights.length ? highlights : null,
      biggestHaulGame,
    };
  }

  const topGames: WrappedTopGame[] = resolvedGames.slice(0, 5).map((g, idx) => {
    const hrs = Math.max(1, Math.round(g.seconds / 3600));
    const earnedCount = trophyCountByTitleId.get(g.titleId) ?? null;
    return {
      rank: idx + 1,
      title: g.titleName,
      hours: hrs,
      pctOfTotal: computeSharePct(hrs, Math.max(1, totalHours)),
      sessions: g.sessions,
      coverUrl: g.coverUrl,
      trophies: trophiesBlock?.hasEarnDates ? earnedCount : null,
      ...(g.catalogId ? { catalogId: g.catalogId } : {}),
    };
  });

  const avgHoursPerActiveDay =
    dayTotals.size > 0
      ? Number((totalHours / dayTotals.size).toFixed(1))
      : null;

  return {
    schema: 2,
    year,
    themeId: `wrap-${year}`,
    availableAt: `${year + 1}-01-01`,
    profile: {
      name: userRow?.name?.trim() || "Player",
      joinedYear,
      avatarAsset: userRow?.image?.trim() || "/avatars/avatar_14.png",
    },
    totals: {
      hours: totalHours,
      gamesPlayed,
      newGamesTried,
      avgHoursPerActiveDay,
    },
    topGames,
    mosaicGames,
    genres,
    rhythm: {
      daysPlayed: dayTotals.size,
      longestStreak: computeLongestStreak([...dayTotals.keys()]),
      weekdayHours: weekdaySec.map((s) => Math.round(s / 3600)),
      biggestDay: {
        date: biggestDate,
        hours: Math.max(0, Math.round(biggestSec / 3600)),
        game: biggestGame,
      },
      mostReturnedGame: {
        title: mostReturnedTitle,
        daysPlayed: mostReturnedDays,
      },
    },
    months,
    hallOfFame,
    trophies: trophiesBlock,
    yearTheme: {
      glitchPattern: (year % 3) as 0 | 1 | 2,
      accentOrder: [0, 1, 2],
    },
  };
}
