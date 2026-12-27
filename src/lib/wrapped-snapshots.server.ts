import type { Sql } from "./db.ts";
import { isEmptyWrapped, type WrappedData, type WrappedHallEntry } from "./wrapped-derived.ts";
import { parseWrappedFixture } from "./wrapped-demo.ts";
import { buildWrappedForUser } from "./wrapped.server.ts";

export const DEFAULT_WRAPPED_TIMEZONE = "Asia/Kolkata";

export type WrappedWindowState = "not_ready" | "provisional" | "locked";

export type LocalCalendarDate = {
  year: number;
  month: number;
  day: number;
  isoDate: string;
};

export type WrappedYearSummary = {
  year: number;
  themeId: string;
  status: "provisional" | "locked";
  topGameTitle: string;
  coverUrl: string | null;
  hours: number;
  highlighted: boolean;
};

export type WrappedApiResponse = {
  status: "ready" | "not_ready" | "empty";
  year: number;
  themeId: string;
  snapshotStatus: "provisional" | "locked" | null;
  availableAt: string;
  timeZone: string;
  highlighted: boolean;
  highlightYear: number | null;
  latestReadyYear: number | null;
  nextYear: number;
  nextAvailableAt: string;
  availableYears: WrappedYearSummary[];
  data: WrappedData | null;
};

export function signatureThemeIdForYear(year: number): string {
  return `wrap-${year}`;
}

export function normalizeTimeZone(raw?: string | null): string {
  const candidate = raw?.trim();
  if (!candidate) return DEFAULT_WRAPPED_TIMEZONE;
  try {
    new Intl.DateTimeFormat("en-CA", { timeZone: candidate }).format(new Date(0));
    return candidate;
  } catch {
    return DEFAULT_WRAPPED_TIMEZONE;
  }
}

export function localCalendarDate(
  now: Date = new Date(),
  timeZone: string = DEFAULT_WRAPPED_TIMEZONE,
): LocalCalendarDate {
  const tz = normalizeTimeZone(timeZone);
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: tz,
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
 * Date rules (user's local calendar):
 * - Year Y covers 1 Jan..31 Dec of Y.
 * - Released on 1 Jan of Y+1 (no December preview).
 * - 1..15 Jan of Y+1: provisional (highlighted + recalculated on late syncs).
 * - After 15 Jan of Y+1: locked permanently.
 */
export function wrappedWindowState(
  targetYear: number,
  local: LocalCalendarDate,
): WrappedWindowState {
  if (local.year < targetYear + 1) return "not_ready";
  if (local.year === targetYear + 1 && local.month === 1 && local.day <= 15) {
    return "provisional";
  }
  return "locked";
}

export function isHighlightWindow(
  targetYear: number,
  local: LocalCalendarDate,
): boolean {
  return wrappedWindowState(targetYear, local) === "provisional";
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

function parseSnapshotPayload(raw: unknown, row: SnapshotRow): WrappedData | null {
  try {
    const obj = typeof raw === "string" ? (JSON.parse(raw) as unknown) : raw;
    const parsed = parseWrappedFixture(obj);
    return {
      ...parsed,
      schema: parsed.schema || row.schema_version || 1,
      year: row.year,
      themeId: row.theme_id || parsed.themeId || signatureThemeIdForYear(row.year),
      status: row.status,
      availableAt: `${row.year + 1}-01-01`,
    };
  } catch {
    return null;
  }
}

async function listCandidateCompletedYears(
  sql: Sql,
  userId: string,
  localYear: number,
): Promise<number[]> {
  const [snapYears, activityYears] = await Promise.all([
    sql.query<{ year: number | string }>(
      `select year from wrapped_snapshots where user_id = $1 and year < $2 order by year desc`,
      [userId, localYear],
    ),
    sql.query<{ yr: number | string }>(
      `select distinct substr(e.created_date, 1, 4)::int as yr
         from ps5_activity_events e
        where e.user_id = $1
          and e.total_fg_time > 0
          and substr(e.created_date, 1, 4) ~ '^[0-9]{4}$'
          and substr(e.created_date, 1, 4)::int < $2
          and substr(e.created_date, 1, 4)::int >= 2000
        order by yr desc`,
      [userId, localYear],
    ),
  ]);
  const set = new Set<number>();
  for (const r of snapYears) set.add(Number(r.year));
  for (const r of activityYears) set.add(Number(r.yr));
  return [...set].filter((y) => Number.isInteger(y) && y < localYear).sort((a, b) => b - a);
}

async function upsertSnapshotForYear(
  sql: Sql,
  userId: string,
  year: number,
  windowState: "provisional" | "locked",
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

  // Never mutate a locked snapshot.
  if (existing && existing.status === "locked") {
    return existing;
  }

  const built = await buildWrappedForUser(sql, userId, year);
  if (isEmptyWrapped(built)) {
    return existing;
  }

  const themeId = existing?.theme_id || signatureThemeIdForYear(year);
  const payload: WrappedData = {
    ...built,
    schema: 2,
    themeId,
    status: windowState,
    availableAt: `${year + 1}-01-01`,
  };
  const payloadJson = JSON.stringify(payload);

  // Idempotent insert/recompute while provisional; locks cleanly after 15 Jan.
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
    [userId, year, themeId, windowState, payloadJson],
  );

  if (rows[0]) return rows[0];
  // Another request may have concurrently locked the row.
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

export async function resolveWrappedResponse(
  sql: Sql,
  userId: string,
  options: {
    year?: number | null;
    timeZone?: string | null;
    now?: Date;
  } = {},
): Promise<WrappedApiResponse> {
  const timeZone = normalizeTimeZone(options.timeZone);
  const local = localCalendarDate(options.now ?? new Date(), timeZone);
  const nextYear = local.year;
  const nextAvailableAt = `${local.year + 1}-01-01`;

  // Materialize/sync every completed year with dated data (retroactive & idempotent).
  const candidateYears = await listCandidateCompletedYears(sql, userId, local.year);
  const summaries: WrappedYearSummary[] = [];
  const snapshotByYear = new Map<number, WrappedData>();

  for (const yr of candidateYears) {
    const win = wrappedWindowState(yr, local);
    if (win === "not_ready") continue;
    const row = await upsertSnapshotForYear(sql, userId, yr, win);
    if (!row) continue;
    const parsed = parseSnapshotPayload(row.payload, row);
    if (!parsed || isEmptyWrapped(parsed)) continue;
    snapshotByYear.set(yr, parsed);
    summaries.push({
      year: yr,
      themeId: parsed.themeId ?? row.theme_id ?? signatureThemeIdForYear(yr),
      status: row.status,
      topGameTitle: parsed.topGames[0]?.title ?? "",
      coverUrl: parsed.topGames[0]?.coverUrl ?? null,
      hours: parsed.totals.hours,
      highlighted: win === "provisional",
    });
  }

  summaries.sort((a, b) => b.year - a.year);
  const latestReadyYear = summaries[0]?.year ?? null;
  const highlightCandidate = local.year - 1;
  const highlightYear =
    isHighlightWindow(highlightCandidate, local) &&
    snapshotByYear.has(highlightCandidate)
      ? highlightCandidate
      : null;

  // If no explicit year requested: serve latest ready year, else nextYear not_ready.
  const targetYear =
    options.year && Number.isInteger(options.year)
      ? options.year
      : (latestReadyYear ?? nextYear);

  const windowState = wrappedWindowState(targetYear, local);
  if (windowState === "not_ready") {
    return {
      status: "not_ready",
      year: targetYear,
      themeId: signatureThemeIdForYear(targetYear),
      snapshotStatus: null,
      availableAt: `${targetYear + 1}-01-01`,
      timeZone,
      highlighted: false,
      highlightYear,
      latestReadyYear,
      nextYear,
      nextAvailableAt,
      availableYears: summaries,
      data: null,
    };
  }

  let data = snapshotByYear.get(targetYear) ?? null;
  if (!data) {
    const row = await upsertSnapshotForYear(sql, userId, targetYear, windowState);
    if (row) {
      data = parseSnapshotPayload(row.payload, row);
    }
  }

  if (!data || isEmptyWrapped(data)) {
    return {
      status: "empty",
      year: targetYear,
      themeId: signatureThemeIdForYear(targetYear),
      snapshotStatus: null,
      availableAt: `${targetYear + 1}-01-01`,
      timeZone,
      highlighted: false,
      highlightYear,
      latestReadyYear,
      nextYear,
      nextAvailableAt,
      availableYears: summaries,
      data: null,
    };
  }

  // Enrich Through the Years strictly from completed prior snapshots (< targetYear)
  // so tapping a year opens that exact saved Wrapped in its own theme.
  const throughTheYears: WrappedHallEntry[] = summaries
    .filter((s) => s.year < targetYear)
    .map((s) => ({
      year: s.year,
      title: s.topGameTitle,
      coverUrl: s.coverUrl,
      hours: s.hours,
      themeId: s.themeId,
    }));

  const enriched: WrappedData = {
    ...data,
    themeId: data.themeId ?? signatureThemeIdForYear(targetYear),
    status: data.status ?? windowState,
    availableAt: `${targetYear + 1}-01-01`,
    hallOfFame: throughTheYears,
  };

  return {
    status: "ready",
    year: targetYear,
    themeId: enriched.themeId!,
    snapshotStatus: enriched.status === "locked" ? "locked" : "provisional",
    availableAt: enriched.availableAt!,
    timeZone,
    highlighted: isHighlightWindow(targetYear, local),
    highlightYear,
    latestReadyYear,
    nextYear,
    nextAvailableAt,
    availableYears: summaries,
    data: enriched,
  };
}
