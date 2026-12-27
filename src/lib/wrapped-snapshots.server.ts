import type { Sql } from "./db.ts";
import { isEmptyWrapped, type WrappedData, type WrappedHallEntry } from "./wrapped-derived.ts";
import { parseWrappedFixture } from "./wrapped-demo.ts";
import { buildWrappedForUser } from "./wrapped.server.ts";

/** Canonical Wrapped timezone — server decides every window and session year in IST. */
export const WRAPPED_TIMEZONE = "Asia/Kolkata";

export type WrappedWindowState = "not_ready" | "so_far" | "provisional" | "locked";

export type LocalCalendarDate = {
  year: number;
  month: number;
  day: number;
  isoDate: string;
};

export type WrappedYearSummary = {
  year: number;
  themeId: string;
  status: "so_far" | "provisional" | "locked";
  title: string;
  topGameTitle: string;
  coverUrl: string | null;
  hours: number;
  showOnStats: boolean;
};

export type WrappedApiResponse = {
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
  availableYears: WrappedYearSummary[];
  data: WrappedData | null;
};

export function signatureThemeIdForYear(year: number): string {
  return `wrap-${year}`;
}

export function localCalendarDate(
  now: Date = new Date(),
  timeZone: string = WRAPPED_TIMEZONE,
): LocalCalendarDate {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(now);
  const get = (type: string) =>
    Number(parts.find((p) => p.type === type)?.value ?? 0);
  const year = get("year");
  const month = get("month");
  const day = get("day");
  return {
    year,
    month,
    day,
    isoDate: `${String(year).padStart(4, "0")}-${String(month).padStart(2, "0")}-${String(day).padStart(2, "0")}`,
  };
}

/**
 * Converts a PS5 `created_date` string (real DB rows are UTC ISO-8601 with `Z`,
 * e.g. `2026-12-23T17:03:20.00Z`) to its `YYYY-MM-DD` calendar date in IST.
 */
export function sessionIstDate(createdDate: string): string | null {
  const trimmed = createdDate.trim();
  if (!trimmed) return null;
  if (/^\d{4}-\d{2}-\d{2}$/.test(trimmed)) {
    return trimmed;
  }
  const dt = new Date(trimmed);
  if (Number.isNaN(dt.getTime())) return null;
  return localCalendarDate(dt, WRAPPED_TIMEZONE).isoDate;
}

export function sessionIstYear(createdDate: string): number | null {
  const iso = sessionIstDate(createdDate);
  if (!iso) return null;
  const yr = Number(iso.slice(0, 4));
  return Number.isInteger(yr) && yr >= 2000 && yr <= 2100 ? yr : null;
}

/**
 * Server-enforced date rules in Asia/Kolkata (IST):
 * - Before 15 Dec Y: not_ready
 * - 15-31 Dec Y: so_far ("Y so far", open & updating, shown on Stats)
 * - 1-7 Jan Y+1: provisional ("Your Y Wrapped", still updating, shown on Stats)
 * - From 00:00 IST on 8 Jan Y+1: locked ("Your Y Wrapped", hidden from Stats)
 */
export function wrappedWindowState(
  targetYear: number,
  local: LocalCalendarDate,
): WrappedWindowState {
  if (local.year < targetYear) return "not_ready";
  if (local.year === targetYear) {
    return local.month === 12 && local.day >= 15 ? "so_far" : "not_ready";
  }
  if (local.year === targetYear + 1 && local.month === 1 && local.day <= 7) {
    return "provisional";
  }
  return "locked";
}

export function wrappedDisplayTitle(
  year: number,
  state: WrappedWindowState | "empty",
): string | null {
  if (state === "so_far") return `${year} so far`;
  if (state === "provisional" || state === "locked") {
    return `Your ${year} Wrapped`;
  }
  return null;
}

export function shouldShowWrappedOnStats(
  state: WrappedWindowState | "empty",
): boolean {
  return state === "so_far" || state === "provisional";
}

/**
 * Which Wrapped year (if any) belongs on the Stats screen right now:
 * - 15-31 Dec Y -> Y ("Y so far")
 * - 1-7 Jan Y+1 -> Y ("Your Y Wrapped")
 * - All other dates -> null (completely hidden, never revived by late syncs)
 */
export function activeStatsWrappedYear(local: LocalCalendarDate): number | null {
  if (local.month === 12 && local.day >= 15) return local.year;
  if (local.month === 1 && local.day <= 7) return local.year - 1;
  return null;
}

type SnapshotRow = {
  user_id: string;
  year: number;
  schema_version: number;
  theme_id: string;
  status: "provisional" | "locked";
  payload: unknown;
  computed_at: string;
  locked_at: string | null;
};

function istYearSql(col = "e.created_date"): string {
  return `case
    when ${col} ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}[T ]'
      then extract(year from (${col}::timestamptz at time zone 'Asia/Kolkata'))::int
    when ${col} ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
      then substr(${col}, 1, 4)::int
    else null
  end`;
}

function normTitle(title: string): string {
  return title.toLowerCase().replace(/[^a-z0-9]+/g, "");
}

function parseSnapshotPayload(raw: unknown, row: SnapshotRow, local: LocalCalendarDate): WrappedData | null {
  try {
    const obj = typeof raw === "string" ? (JSON.parse(raw) as unknown) : raw;
    const parsed = parseWrappedFixture(obj);
    const win = wrappedWindowState(row.year, local);
    const effectiveState =
      row.status === "locked" ? "locked" : win === "so_far" ? "so_far" : "provisional";
    return {
      ...parsed,
      schema: parsed.schema || row.schema_version || 2,
      year: row.year,
      themeId: row.theme_id || parsed.themeId || signatureThemeIdForYear(row.year),
      status: effectiveState,
      title: wrappedDisplayTitle(row.year, effectiveState),
      availableAt: `${row.year}-12-15`,
    };
  } catch {
    return null;
  }
}

/**
 * Merges freshly recomputed playtime metrics with saved names, cover artwork,
 * and catalogIds from an existing locked snapshot so late sessions update hours/
 * rankings/genres/months/streaks without letting library edits alter saved art
 * or titles for games already in that snapshot.
 */
export function mergeLockedSnapshotWithFresh(
  existing: WrappedData,
  fresh: WrappedData,
  themeId: string,
): WrappedData {
  const savedGames = new Map<
    string,
    { title: string; coverUrl: string | null; catalogId?: string | null }
  >();
  const remember = (
    title: string,
    coverUrl: string | null,
    catalogId?: string | null,
  ) => {
    const key = normTitle(title);
    if (!key) return;
    if (!savedGames.has(key)) {
      savedGames.set(key, { title, coverUrl, ...(catalogId !== undefined ? { catalogId } : {}) });
    }
  };

  for (const g of existing.topGames) remember(g.title, g.coverUrl, g.catalogId);
  for (const g of existing.mosaicGames ?? []) remember(g.title, g.coverUrl, g.catalogId);
  for (const m of existing.months) remember(m.topGame.title, m.topGame.coverUrl);

  const savedGenreCovers = new Map<string, string | null>();
  for (const g of existing.genres) {
    savedGenreCovers.set(g.name.toLowerCase(), g.topGameCover ?? null);
  }

  const savedHighlightCovers = new Map<string, string | null>();
  for (const h of existing.trophies?.highlights ?? []) {
    savedHighlightCovers.set(normTitle(h.game), h.coverUrl);
  }

  const keepGame = (title: string, coverUrl: string | null, catalogId?: string | null) => {
    const saved = savedGames.get(normTitle(title));
    if (!saved) {
      return { title, coverUrl, ...(catalogId ? { catalogId } : {}) };
    }
    return {
      title: saved.title,
      coverUrl: saved.coverUrl,
      ...(saved.catalogId ? { catalogId: saved.catalogId } : {}),
    };
  };

  return {
    ...fresh,
    schema: Math.max(2, existing.schema || 2),
    year: existing.year,
    themeId,
    status: "locked",
    title: wrappedDisplayTitle(existing.year, "locked"),
    availableAt: `${existing.year}-12-15`,
    profile: existing.profile,
    topGames: fresh.topGames.map((g) => {
      const kept = keepGame(g.title, g.coverUrl, g.catalogId);
      return {
        ...g,
        title: kept.title,
        coverUrl: kept.coverUrl,
        ...(kept.catalogId ? { catalogId: kept.catalogId } : { catalogId: undefined }),
      };
    }),
    mosaicGames: (fresh.mosaicGames ?? []).map((g) => keepGame(g.title, g.coverUrl, g.catalogId)),
    genres: fresh.genres.map((g) => ({
      ...g,
      topGameCover: savedGenreCovers.has(g.name.toLowerCase())
        ? (savedGenreCovers.get(g.name.toLowerCase()) ?? null)
        : (g.topGameCover ?? null),
    })),
    months: fresh.months.map((m) => {
      const kept = keepGame(m.topGame.title, m.topGame.coverUrl);
      return {
        ...m,
        topGame: {
          ...m.topGame,
          title: kept.title,
          coverUrl: kept.coverUrl,
        },
      };
    }),
    rhythm: {
      ...fresh.rhythm,
      biggestDay: {
        ...fresh.rhythm.biggestDay,
        game: savedGames.get(normTitle(fresh.rhythm.biggestDay.game))?.title ?? fresh.rhythm.biggestDay.game,
      },
      mostReturnedGame: {
        ...fresh.rhythm.mostReturnedGame,
        title:
          savedGames.get(normTitle(fresh.rhythm.mostReturnedGame.title))?.title ??
          fresh.rhythm.mostReturnedGame.title,
      },
    },
    trophies: fresh.trophies
      ? {
          ...fresh.trophies,
          highlights: fresh.trophies.highlights
            ? fresh.trophies.highlights.map((h) => ({
                ...h,
                coverUrl: savedHighlightCovers.has(normTitle(h.game))
                  ? (savedHighlightCovers.get(normTitle(h.game)) ?? null)
                  : h.coverUrl,
              }))
            : null,
        }
      : null,
    hallOfFame: existing.hallOfFame,
  };
}

async function listCandidateYears(
  sql: Sql,
  userId: string,
  local: LocalCalendarDate,
): Promise<number[]> {
  const istYr = istYearSql("e.created_date");
  const maxOpenYear = local.month === 12 && local.day >= 15 ? local.year : local.year - 1;
  const [snapYears, activityYears] = await Promise.all([
    sql.query<{ year: number | string }>(
      `select year from wrapped_snapshots where user_id = $1 and year <= $2 order by year desc`,
      [userId, maxOpenYear],
    ),
    sql.query<{ yr: number | string }>(
      `select distinct ${istYr} as yr
         from ps5_activity_events e
        where e.user_id = $1
          and e.total_fg_time > 0
          and (${istYr}) is not null
          and (${istYr}) <= $2
          and (${istYr}) >= 2000
        order by yr desc`,
      [userId, maxOpenYear],
    ),
  ]);
  const set = new Set<number>();
  for (const r of snapYears) set.add(Number(r.year));
  for (const r of activityYears) set.add(Number(r.yr));
  return [...set]
    .filter((y) => Number.isInteger(y) && wrappedWindowState(y, local) !== "not_ready")
    .sort((a, b) => b - a);
}

async function upsertOpenOrLockSnapshot(
  sql: Sql,
  userId: string,
  year: number,
  windowState: "so_far" | "provisional" | "locked",
): Promise<SnapshotRow | null> {
  const existingRows = await sql.query<SnapshotRow>(
    `select user_id, year, schema_version, theme_id, status, payload,
            computed_at::text as computed_at, locked_at::text as locked_at
       from wrapped_snapshots
      where user_id = $1 and year = $2
      limit 1`,
    [userId, year],
  );
  const existing = existingRows[0] ?? null;

  // Duplicate uploads and library edits NEVER touch an already-locked snapshot.
  if (existing && existing.status === "locked") {
    return existing;
  }

  const built = await buildWrappedForUser(sql, userId, year);
  if (isEmptyWrapped(built)) {
    return existing;
  }

  const dbStatus: "provisional" | "locked" = windowState === "locked" ? "locked" : "provisional";
  const themeId = existing?.theme_id || signatureThemeIdForYear(year);
  const payload: WrappedData = {
    ...built,
    schema: 2,
    themeId,
    status: windowState,
    title: wrappedDisplayTitle(year, windowState),
    availableAt: `${year}-12-15`,
  };

  const rows = await sql.query<SnapshotRow>(
    `insert into wrapped_snapshots (
       user_id, year, schema_version, theme_id, status, payload, computed_at, locked_at
     )
     values ($1, $2, 2, $3, $4, $5::jsonb, now(), case when $4 = 'locked' then now() else null end)
     on conflict (user_id, year) do update
       set schema_version = excluded.schema_version,
           theme_id = wrapped_snapshots.theme_id,
           status = excluded.status,
           payload = excluded.payload,
           computed_at = now(),
           locked_at = case
             when excluded.status = 'locked' then coalesce(wrapped_snapshots.locked_at, now())
             else null
           end
       where wrapped_snapshots.status = 'provisional'
     returning user_id, year, schema_version, theme_id, status, payload,
               computed_at::text as computed_at, locked_at::text as locked_at`,
    [userId, year, themeId, dbStatus, JSON.stringify(payload)],
  );

  if (rows[0]) return rows[0];
  const refetched = await sql.query<SnapshotRow>(
    `select user_id, year, schema_version, theme_id, status, payload,
            computed_at::text as computed_at, locked_at::text as locked_at
       from wrapped_snapshots
      where user_id = $1 and year = $2
      limit 1`,
    [userId, year],
  );
  return refetched[0] ?? null;
}

/**
 * Called ONLY when `ingestPs5Activity` inserts brand-new session rows dated
 * in a locked year (never on duplicate uploads or library edits).
 * Recalculates playtime-derived stats while preserving theme_id, lock state,
 * and saved names/artwork for games already in the snapshot.
 */
export async function recalculateLockedWrappedYear(
  sql: Sql,
  userId: string,
  year: number,
  now: Date = new Date(),
): Promise<boolean> {
  const existingRows = await sql.query<SnapshotRow>(
    `select user_id, year, schema_version, theme_id, status, payload,
            computed_at::text as computed_at, locked_at::text as locked_at
       from wrapped_snapshots
      where user_id = $1 and year = $2
      limit 1`,
    [userId, year],
  );
  const existing = existingRows[0];
  if (!existing || existing.status !== "locked") {
    return false;
  }

  const local = localCalendarDate(now, WRAPPED_TIMEZONE);
  const parsedExisting = parseSnapshotPayload(existing.payload, existing, local);
  const fresh = await buildWrappedForUser(sql, userId, year);
  if (isEmptyWrapped(fresh)) {
    return false;
  }

  const merged = parsedExisting
    ? mergeLockedSnapshotWithFresh(parsedExisting, fresh, existing.theme_id)
    : {
        ...fresh,
        schema: 2,
        themeId: existing.theme_id,
        status: "locked" as const,
        title: wrappedDisplayTitle(year, "locked"),
        availableAt: `${year}-12-15`,
      };

  await sql.query(
    `update wrapped_snapshots
        set payload = $3::jsonb,
            computed_at = now()
      where user_id = $1
        and year = $2
        and status = 'locked'`,
    [userId, year, JSON.stringify(merged)],
  );
  return true;
}

/**
 * Scheduled lock job (runs at 00:00 IST on 8 Jan via `/api/cron/wrapped-lock`).
 * Locks every due provisional snapshot and materializes+locks any missed
 * completed years that have dated PS5 sessions — even if nobody opened the app.
 */
export async function lockDueWrappedSnapshots(
  sql: Sql,
  now: Date = new Date(),
): Promise<{ locked: number; created: number }> {
  const local = localCalendarDate(now, WRAPPED_TIMEZONE);
  let locked = 0;
  let created = 0;

  // 1. Lock all existing provisional snapshots that are now past 7 Jan Y+1 IST.
  const provRows = await sql.query<{ user_id: string; year: number }>(
    `select user_id, year from wrapped_snapshots where status = 'provisional'`,
  );
  for (const row of provRows) {
    if (wrappedWindowState(Number(row.year), local) !== "locked") continue;
    const updated = await upsertOpenOrLockSnapshot(sql, row.user_id, Number(row.year), "locked");
    if (updated?.status === "locked") locked += 1;
  }

  // 2. Materialize & lock any completed year with dated activity that lacks a row.
  const istYr = istYearSql("e.created_date");
  const missingRows = await sql.query<{ user_id: string; yr: number | string }>(
    `select distinct e.user_id, ${istYr} as yr
       from ps5_activity_events e
      where e.total_fg_time > 0
        and (${istYr}) is not null
        and (${istYr}) >= 2000
        and (${istYr}) < $1
        and not exists (
          select 1 from wrapped_snapshots ws
           where ws.user_id = e.user_id
             and ws.year = (${istYr})
        )`,
    [local.year],
  );
  for (const row of missingRows) {
    const yr = Number(row.yr);
    if (wrappedWindowState(yr, local) !== "locked") continue;
    const inserted = await upsertOpenOrLockSnapshot(sql, row.user_id, yr, "locked");
    if (inserted?.status === "locked") created += 1;
  }

  return { locked, created };
}

export async function resolveWrappedResponse(
  sql: Sql,
  userId: string,
  options: {
    year?: number | null;
    now?: Date;
  } = {},
): Promise<WrappedApiResponse> {
  const local = localCalendarDate(options.now ?? new Date(), WRAPPED_TIMEZONE);
  const statsYearCandidate = activeStatsWrappedYear(local);

  const candidateYears = await listCandidateYears(sql, userId, local);
  const summaries: WrappedYearSummary[] = [];
  const snapshotByYear = new Map<number, WrappedData>();

  for (const yr of candidateYears) {
    const win = wrappedWindowState(yr, local);
    if (win === "not_ready") continue;
    const row = await upsertOpenOrLockSnapshot(sql, userId, yr, win);
    if (!row) continue;
    const parsed = parseSnapshotPayload(row.payload, row, local);
    if (!parsed || isEmptyWrapped(parsed)) continue;
    const effectiveState: "so_far" | "provisional" | "locked" =
      row.status === "locked" ? "locked" : win === "so_far" ? "so_far" : "provisional";
    snapshotByYear.set(yr, parsed);
    summaries.push({
      year: yr,
      themeId: parsed.themeId ?? row.theme_id ?? signatureThemeIdForYear(yr),
      status: effectiveState,
      title: wrappedDisplayTitle(yr, effectiveState) ?? `Your ${yr} Wrapped`,
      topGameTitle: parsed.topGames[0]?.title ?? "",
      coverUrl: parsed.topGames[0]?.coverUrl ?? null,
      hours: parsed.totals.hours,
      showOnStats: shouldShowWrappedOnStats(effectiveState),
    });
  }

  summaries.sort((a, b) => b.year - a.year);

  // Stats card appears ONLY during 15 Dec Y..7 Jan Y+1 IST when that year has data.
  // A late sync for a locked year never brings the Stats card back.
  const activeStatsYear =
    statsYearCandidate !== null && snapshotByYear.has(statsYearCandidate)
      ? statsYearCandidate
      : null;

  const targetYear =
    options.year && Number.isInteger(options.year)
      ? options.year
      : (activeStatsYear ?? summaries[0]?.year ?? local.year);

  const windowState = wrappedWindowState(targetYear, local);
  if (windowState === "not_ready") {
    return {
      status: "not_ready",
      year: targetYear,
      title: null,
      themeId: signatureThemeIdForYear(targetYear),
      snapshotStatus: null,
      availableAt: `${targetYear}-12-15`,
      timeZone: WRAPPED_TIMEZONE,
      showOnStats: false,
      statsYear: activeStatsYear,
      nextAvailableLabel: "Arrives 15 December",
      availableYears: summaries,
      data: null,
    };
  }

  let data = snapshotByYear.get(targetYear) ?? null;
  if (!data) {
    const row = await upsertOpenOrLockSnapshot(sql, userId, targetYear, windowState);
    if (row) {
      data = parseSnapshotPayload(row.payload, row, local);
    }
  }

  if (!data || isEmptyWrapped(data)) {
    return {
      status: "empty",
      year: targetYear,
      title: null,
      themeId: signatureThemeIdForYear(targetYear),
      snapshotStatus: null,
      availableAt: `${targetYear}-12-15`,
      timeZone: WRAPPED_TIMEZONE,
      showOnStats: false,
      statsYear: activeStatsYear,
      nextAvailableLabel: "Arrives 15 December",
      availableYears: summaries,
      data: null,
    };
  }

  const effectiveStatus: "so_far" | "provisional" | "locked" =
    data.status === "locked" ? "locked" : windowState === "so_far" ? "so_far" : "provisional";

  // "Through the years" strictly lists earlier years only (< targetYear).
  const throughTheYears: WrappedHallEntry[] = summaries
    .filter((s) => s.year < targetYear)
    .map((s) => ({
      year: s.year,
      title: s.topGameTitle,
      coverUrl: s.coverUrl,
      hours: s.hours,
      themeId: s.themeId,
    }));

  const title = wrappedDisplayTitle(targetYear, effectiveStatus);
  const enriched: WrappedData = {
    ...data,
    themeId: data.themeId ?? signatureThemeIdForYear(targetYear),
    status: effectiveStatus,
    title,
    availableAt: `${targetYear}-12-15`,
    hallOfFame: throughTheYears,
  };

  return {
    status: effectiveStatus,
    year: targetYear,
    title,
    themeId: enriched.themeId!,
    snapshotStatus: effectiveStatus === "locked" ? "locked" : "provisional",
    availableAt: enriched.availableAt!,
    timeZone: WRAPPED_TIMEZONE,
    showOnStats: activeStatsYear !== null && targetYear === activeStatsYear,
    statsYear: activeStatsYear,
    nextAvailableLabel: "Arrives 15 December",
    availableYears: summaries,
    data: enriched,
  };
}
