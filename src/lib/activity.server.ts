import { createHash, randomBytes, randomUUID } from "node:crypto";
import type { Sql } from "./db.ts";
import type { ActivityEventInput, LinkPs5TitleInput } from "./activity-schema.ts";
import { searchIgdb } from "./igdb.server.ts";
import {
  compactTitle,
  normalizeTitle,
  pickTitleMatch,
  TITLE_MATCH_MIN_SIMILARITY,
} from "./normalize-title.ts";
import { normalizePlayStationTitleId } from "./playstation-titles.server.ts";

const TOKEN_PREFIX = "ssps5_";

function hashToken(token: string): string {
  return createHash("sha256").update(token, "utf8").digest("hex");
}

function newDeviceToken(): string {
  return `${TOKEN_PREFIX}${randomBytes(32).toString("base64url")}`;
}

export async function createPs5Device(sql: Sql, userId: string, name = "PS5") {
  const id = randomUUID();
  const token = newDeviceToken();
  await sql.query(
    `insert into ps5_devices (id, user_id, name, token_hash) values ($1, $2, $3, $4)`,
    [id, userId, name, hashToken(token)],
  );
  return { id, name, token };
}

export async function listPs5Devices(sql: Sql, userId: string) {
  return sql.query(
    `select id, name, created_at::text as "createdAt", last_seen_at::text as "lastSeenAt"
       from ps5_devices
      where user_id = $1
      order by created_at desc`,
    [userId],
  );
}

export async function authenticatePs5Device(
  sql: Sql,
  deviceId: string,
  token: string,
) {
  const rows = await sql.query<{ id: string; user_id: string }>(
    `select id, user_id
       from ps5_devices
      where id = $1 and token_hash = $2
      limit 1`,
    [deviceId, hashToken(token)],
  );
  const row = rows[0];
  if (!row) {
    throw Object.assign(new Error("Invalid PS5 device credentials"), {
      status: 401,
    });
  }
  return { id: row.id, userId: row.user_id };
}

async function syncPs5PlaytimeToLibrary(sql: Sql, userId: string): Promise<void> {
  const totals = await sql.query<{
    name: string;
    linked_catalog_id: string | null;
    seconds: number | string;
  }>(
    `select t.name as name,
            max(ptl.catalog_id) as linked_catalog_id,
            sum(e.total_fg_time)::bigint as seconds
       from ps5_activity_events e
       join lateral (
         select t.name, t.platform
           from playstation_titles t
          where t.platform = ${platformExpression()}
            and t.title_id = e.title_id
            and t.is_game = true
          order by case t.region
            when 'IN' then 0
            when 'AS' then 1
            when 'EP' then 2
            when 'UP' then 3
            when 'JP' then 4
            when 'HP' then 5
            else 6
          end
          limit 1
       ) t on true
       left join ps5_title_links ptl
         on ptl.user_id = $1
        and ptl.platform = t.platform
        and ptl.title_id = e.title_id
      where e.user_id = $1
      group by t.platform, e.title_id, t.name`,
    [userId],
  );
  const entries = await loadLibraryTitles(sql, userId);
  const secondsByEntry = new Map<number, number>();
  for (const row of totals) {
    const entry = row.linked_catalog_id
      ? entries.find((candidate) => candidate.catalog_id === row.linked_catalog_id)
      : findLibraryTitle(entries, row.name);
    if (!entry) continue;
    secondsByEntry.set(
      entry.id,
      (secondsByEntry.get(entry.id) ?? 0) + Number(row.seconds),
    );
  }
  for (const [id, seconds] of secondsByEntry) {
    await sql.query(
      `update game_entries
          set playtime_seconds = $1::bigint,
              hours = round($1::bigint / 3600.0, 1),
              playtime_source = 'ps5',
              updated_at = now()
        where id = $2 and user_id = $3`,
      [seconds, id, userId],
    );
  }
}

export async function ingestPs5Activity(
  sql: Sql,
  device: { id: string; userId: string },
  events: ActivityEventInput[],
): Promise<{ accepted: number; duplicates: number }> {
  let accepted = 0;
  let duplicates = 0;

  for (const event of events) {
    const rows = await sql.query<{ inserted: boolean }>(
      `insert into ps5_activity_events
        (user_id, device_id, source_rowid, title_id, title_name, created_date, total_fg_time)
       values ($1, $2, $3, $4, $5, $6, $7)
       on conflict (device_id, source_rowid) do nothing
       returning true as inserted`,
      [
        device.userId,
        device.id,
        event.sourceRowid,
        event.titleId,
        event.titleName ?? null,
        event.createdDate,
        event.totalFgTime,
      ],
    );

    if (rows.length) accepted += 1;
    else duplicates += 1;
  }

  await sql.query(
    `update ps5_devices set last_seen_at = now() where id = $1`,
    [device.id],
  );

  // Make actual PS5 playtime visible on the user's library entries.
  await syncPs5PlaytimeToLibrary(sql, device.userId);

  return { accepted, duplicates };
}

export type ActivityDashboard = {
  totals: {
    seconds: number;
    sessions: number;
    games: number;
    days: number;
  };
  recent: Array<{
    titleId: string;
    titleName: string | null;
    createdDate: string;
    seconds: number;
    platform: "ps4" | "ps5";
    libraryGameId: number | null;
    catalogId: string | null;
    linkedTitle: string | null;
    coverUrl: string | null;
    headerUrl: string | null;
  }>;
  games: Array<{
    titleId: string;
    titleName: string;
    seconds: number;
    sessions: number;
    lastPlayed: string;
    platform: "ps4" | "ps5";
    libraryGameId: number | null;
    catalogId: string | null;
    linkedTitle: string | null;
    coverUrl: string | null;
    headerUrl: string | null;
  }>;
  daily: Array<{
    date: string;
    titleId: string;
    titleName: string;
    seconds: number;
    sessions: number;
    platform: "ps4" | "ps5";
    catalogId: string | null;
    linkedTitle: string | null;
    coverUrl: string | null;
    headerUrl: string | null;
  }>;
};

function platformExpression(): string {
  return `case
    when e.title_id like 'PPSA%' then 'ps5'
    when e.title_id like 'CUSA%' then 'ps4'
    else ''
  end`;
}

function ps5TitleLinkJoin(alias: string): string {
  return `left join ps5_title_links ptl
         on ptl.user_id = $1
        and ptl.platform = ${alias}.platform
        and ptl.title_id = e.title_id`;
}

function libraryGameJoin(alias: string): string {
  return `left join lateral (
    select ge.id,
           ge.catalog_id,
           ge.title,
           ge.cover_url,
           ge.header_url
      from game_entries ge
     where ge.user_id = $1
       and (
         (ptl.catalog_id is not null and ge.catalog_id = ptl.catalog_id)
         or (
           ptl.catalog_id is null
           and regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
               regexp_replace(lower(${alias}.name), '[^a-z0-9]+', '', 'g')
         )
       )
     order by case when ptl.catalog_id is not null and ge.catalog_id = ptl.catalog_id then 0 else 1 end,
              ge.updated_at desc
     limit 1
  ) lib on true`;
}

type LibraryTitle = {
  id: number;
  catalog_id: string;
  title: string;
  cover_url: string | null;
  header_url: string | null;
};

type LinkableActivity = {
  titleId: string;
  titleName: string | null;
  platform: "ps4" | "ps5";
  catalogId: string | null;
  linkedTitle: string | null;
  coverUrl: string | null;
  headerUrl: string | null;
  libraryGameId?: number | null;
};

const catalogMatchCache = new Map<
  string,
  {
    at: number;
    match: {
      id: string;
      title: string;
      coverUrl: string | null;
      headerUrl: string | null;
    } | null;
  }
>();
const CATALOG_MATCH_TTL_MS = 6 * 60 * 60 * 1000;

async function loadLibraryTitles(sql: Sql, userId: string): Promise<LibraryTitle[]> {
  return sql.query<LibraryTitle>(
    `select id, catalog_id, title, cover_url, header_url
       from game_entries
      where user_id = $1
      order by updated_at desc, id desc`,
    [userId],
  );
}

function findLibraryTitle(
  entries: LibraryTitle[],
  ps5Name: string,
): LibraryTitle | undefined {
  const key = compactTitle(ps5Name);
  if (!key) return undefined;
  return entries.find((entry) => compactTitle(entry.title) === key);
}

function applyLibraryTitle(row: LinkableActivity, entry: LibraryTitle) {
  row.catalogId = entry.catalog_id;
  row.linkedTitle = entry.title;
  row.coverUrl = entry.cover_url;
  row.headerUrl = entry.header_url;
  if ("libraryGameId" in row) row.libraryGameId = entry.id;
}

async function searchCatalogTitle(title: string) {
  const key = compactTitle(title);
  const cached = key ? catalogMatchCache.get(key) : undefined;
  if (cached && Date.now() - cached.at < CATALOG_MATCH_TTL_MS) return cached.match;
  let match: {
    id: string;
    title: string;
    coverUrl: string | null;
    headerUrl: string | null;
  } | null = null;
  try {
    const needle = normalizeTitle(title);
    const hits = needle ? await searchIgdb(needle) : [];
    const picked = pickTitleMatch(title, hits);
    if (!picked) {
      console.info(
        `PS5 title left unlinked: ${JSON.stringify(title)} (no catalog name scored >= ${TITLE_MATCH_MIN_SIMILARITY})`,
      );
    } else {
      match = {
        id: picked.hit.id,
        title: picked.hit.title,
        coverUrl: picked.hit.coverUrl,
        headerUrl: picked.hit.headerUrl,
      };
    }
  } catch {
    console.info(
      `PS5 title left unlinked: ${JSON.stringify(title)} (catalog search failed)`,
    );
  }
  if (key) catalogMatchCache.set(key, { at: Date.now(), match });
  return match;
}

async function rememberTitleIdentity(
  sql: Sql,
  catalogId: string,
  row: LinkableActivity,
) {
  await sql.query(
    `insert into catalog_trophy_identities (
       catalog_id, platform, title_id, resolver_version, updated_at
     ) values ($1, $2, $3, 2, now())
     on conflict (catalog_id, platform, title_id)
     do update set resolver_version = excluded.resolver_version,
                   updated_at = now()`,
    [catalogId, row.platform, row.titleId],
  );
}

async function linkActivityRows(
  sql: Sql,
  userId: string,
  rows: LinkableActivity[],
) {
  const entries = await loadLibraryTitles(sql, userId);
  const pending = new Map<string, LinkableActivity[]>();
  for (const row of rows) {
    if (row.catalogId || !row.titleName) continue;
    const known = findLibraryTitle(entries, row.titleName);
    if (known?.catalog_id.startsWith("igdb_")) {
      applyLibraryTitle(row, known);
      continue;
    }
    const bucket = pending.get(row.titleName) ?? [];
    bucket.push(row);
    pending.set(row.titleName, bucket);
  }

  let searches = 0;
  for (const [titleName, bucket] of pending) {
    if (searches >= 12) {
      console.info(
        `PS5 title left unlinked: ${JSON.stringify(titleName)} (catalog search cap)`,
      );
      continue;
    }
    searches += 1;
    const match = await searchCatalogTitle(titleName);
    if (!match) continue;
    const raw = findLibraryTitle(entries, titleName);
    const owner = entries.find((entry) => entry.catalog_id === match.id);
    let linked = owner;
    if (raw && !raw.catalog_id.startsWith("igdb_") && !owner) {
      await sql.query(
        `update game_entries
            set catalog_id = $1,
                title = $2,
                cover_url = $3,
                header_url = $4,
                updated_at = now()
          where id = $5 and user_id = $6`,
        [match.id, match.title, match.coverUrl, match.headerUrl, raw.id, userId],
      );
      raw.catalog_id = match.id;
      raw.title = match.title;
      raw.cover_url = match.coverUrl;
      raw.header_url = match.headerUrl;
      linked = raw;
    }
    for (const row of bucket) {
      if (linked) applyLibraryTitle(row, linked);
      else {
        row.catalogId = match.id;
        row.linkedTitle = match.title;
        row.coverUrl = match.coverUrl;
        row.headerUrl = match.headerUrl;
      }
    }
    const seen = new Set<string>();
    for (const row of bucket) {
      const key = `${row.platform}:${row.titleId}`;
      if (seen.has(key)) continue;
      seen.add(key);
      try {
        await rememberTitleIdentity(sql, match.id, row);
      } catch {
        console.info(
          `PS5 title identity was not saved for ${JSON.stringify(row.titleId)}`,
        );
      }
    }
  }
}

export async function setPs5TitleLink(
  sql: Sql,
  userId: string,
  input: LinkPs5TitleInput,
) {
  const titleId = normalizePlayStationTitleId(input.titleId);
  const catalogId = input.catalogId.trim();
  const title = input.title.trim();
  const coverUrl = input.coverUrl ?? null;
  const headerUrl = input.headerUrl ?? null;

  const previous = await sql.query<{ catalog_id: string }>(
    `select catalog_id
       from ps5_title_links
      where user_id = $1 and platform = $2 and title_id = $3
      limit 1`,
    [userId, input.platform, titleId],
  );
  const prevCatalogId = previous[0]?.catalog_id ?? null;

  await sql.query(
    `insert into ps5_title_links (
       user_id, platform, title_id, catalog_id, title, cover_url, header_url, updated_at
     ) values ($1, $2, $3, $4, $5, $6, $7, now())
     on conflict (user_id, platform, title_id)
     do update set catalog_id = excluded.catalog_id,
                   title = excluded.title,
                   cover_url = excluded.cover_url,
                   header_url = excluded.header_url,
                   updated_at = now()`,
    [userId, input.platform, titleId, catalogId, title, coverUrl, headerUrl],
  );

  for (const oldId of new Set(
    [prevCatalogId, input.previousCatalogId ?? null].filter(
      (id): id is string => Boolean(id) && id !== catalogId,
    ),
  )) {
    await sql.query(
      `delete from catalog_trophy_identities
        where catalog_id = $1 and platform = $2 and title_id = $3`,
      [oldId, input.platform, titleId],
    );
  }

  await rememberTitleIdentity(sql, catalogId, {
    titleId,
    titleName: input.titleName ?? title,
    platform: input.platform,
    catalogId,
    linkedTitle: title,
    coverUrl,
    headerUrl,
  });

  if (input.titleName) {
    const cacheKey = compactTitle(input.titleName);
    if (cacheKey) catalogMatchCache.delete(cacheKey);
  }

  await syncPs5PlaytimeToLibrary(sql, userId);

  return {
    ok: true as const,
    platform: input.platform,
    titleId,
    catalogId,
    title,
    coverUrl,
    headerUrl,
  };
}

export async function getActivityDashboard(
  sql: Sql,
  userId: string,
  limit = 100,
  month?: string,
): Promise<ActivityDashboard> {
  const safeLimit = Math.min(200, Math.max(1, limit));
  const platform = platformExpression();

  const titleCount = await sql.query<{ count: number | string }>(
    `select count(*)::bigint as count from playstation_titles`,
  );

  if (Number(titleCount[0]?.count ?? 0) === 0) {
    const { syncPlayStationTitles } = await import("./playstation-titles.server");
    await syncPlayStationTitles(sql);
  }

  // Existing history may predate the current library-sync logic.
  await syncPs5PlaytimeToLibrary(sql, userId);

  const totals = await sql.query<{
    seconds: number | string;
    sessions: number | string;
    games: number | string;
    days: number | string;
  }>(
    `select coalesce(sum(e.total_fg_time), 0)::bigint as seconds,
            count(*)::bigint as sessions,
            count(distinct e.title_id)::bigint as games,
            count(distinct substr(e.created_date, 1, 10))::bigint as days
       from ps5_activity_events e
      where e.user_id = $1
        and exists (
          select 1
            from playstation_titles t
           where t.platform = ${platform}
             and t.title_id = e.title_id
             and t.is_game = true
        )`,
    [userId],
  );

  const recent = await sql.query(
    `select e.title_id as "titleId",
            coalesce(t.name, e.title_name) as "titleName",
            e.created_date as "createdDate",
            e.total_fg_time as seconds,
            t.platform,
            lib.id as "libraryGameId",
            coalesce(ptl.catalog_id, lib.catalog_id) as "catalogId",
            coalesce(ptl.title, lib.title) as "linkedTitle",
            coalesce(lib.cover_url, ptl.cover_url) as "coverUrl",
            coalesce(lib.header_url, ptl.header_url) as "headerUrl"
       from ps5_activity_events e
       join lateral (
         select t.name, t.platform
           from playstation_titles t
          where t.platform = ${platform}
            and t.title_id = e.title_id
            and t.is_game = true
          order by case t.region
            when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
            when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6 end
          limit 1
       ) t on true
       ${ps5TitleLinkJoin("t")}
       ${libraryGameJoin("t")}
      where e.user_id = $1
      order by e.created_date desc, e.id desc
      limit $2`,
    [userId, safeLimit],
  );

  const games = await sql.query(
    `select e.title_id as "titleId",
            max(t.name) as "titleName",
            sum(e.total_fg_time)::bigint as seconds,
            count(*)::bigint as sessions,
            max(e.created_date) as "lastPlayed",
            max(t.platform) as platform,
            max(lib.id) as "libraryGameId",
            coalesce(max(ptl.catalog_id), max(lib.catalog_id)) as "catalogId",
            coalesce(max(ptl.title), max(lib.title)) as "linkedTitle",
            coalesce(max(lib.cover_url), max(ptl.cover_url)) as "coverUrl",
            coalesce(max(lib.header_url), max(ptl.header_url)) as "headerUrl"
       from ps5_activity_events e
       join lateral (
         select t.name, t.platform
           from playstation_titles t
          where t.platform = ${platform}
            and t.title_id = e.title_id
            and t.is_game = true
          order by case t.region
            when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
            when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6 end
          limit 1
       ) t on true
       ${ps5TitleLinkJoin("t")}
       ${libraryGameJoin("t")}
      where e.user_id = $1
      group by e.title_id
      order by sum(e.total_fg_time) desc, max(e.created_date) desc
      limit $2`,
    [userId, safeLimit],
  );

  const monthFilter = month ? `and substr(e.created_date, 1, 7) = $2` : "";
  const daily = await sql.query(
    `select substr(e.created_date, 1, 10) as date,
            e.title_id as "titleId",
            max(t.name) as "titleName",
            sum(e.total_fg_time)::bigint as seconds,
            count(*)::bigint as sessions,
            max(t.platform) as platform,
            coalesce(max(ptl.catalog_id), max(lib.catalog_id)) as "catalogId",
            coalesce(max(ptl.title), max(lib.title)) as "linkedTitle",
            coalesce(max(lib.cover_url), max(ptl.cover_url)) as "coverUrl",
            coalesce(max(lib.header_url), max(ptl.header_url)) as "headerUrl"
       from ps5_activity_events e
       join lateral (
         select t.name, t.platform
           from playstation_titles t
          where t.platform = ${platform}
            and t.title_id = e.title_id
            and t.is_game = true
          order by case t.region
            when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
            when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6 end
          limit 1
       ) t on true
       ${ps5TitleLinkJoin("t")}
       ${libraryGameJoin("t")}
      where e.user_id = $1
        ${monthFilter}
      group by substr(e.created_date, 1, 10), e.title_id
      order by date desc, seconds desc
      limit 5000`,
    month ? [userId, month] : [userId],
  );

  const t = totals[0] ?? { seconds: 0, sessions: 0, games: 0, days: 0 };
  const recentRows = recent.map((row) => ({
    ...row,
    seconds: Number(row.seconds),
  })) as ActivityDashboard["recent"];
  const gameRows = games.map((row) => ({
    ...row,
    seconds: Number(row.seconds),
    sessions: Number(row.sessions),
  })) as ActivityDashboard["games"];
  const dailyRows = daily.map((row) => ({
    ...row,
    seconds: Number(row.seconds),
    sessions: Number(row.sessions),
  })) as ActivityDashboard["daily"];

  try {
    await linkActivityRows(sql, userId, [...recentRows, ...gameRows, ...dailyRows]);
  } catch {
    console.info("PS5 title linking failed");
  }

  return {
    totals: {
      seconds: Number(t.seconds),
      sessions: Number(t.sessions),
      games: Number(t.games),
      days: Number(t.days),
    },
    recent: recentRows,
    games: gameRows,
    daily: dailyRows,
  };
}
