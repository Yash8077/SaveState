import { createHash, randomBytes, randomUUID } from "node:crypto";
import type { Sql } from "./db";
import type { ActivityEventInput } from "./activity-schema";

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
  await sql.query(
    `with totals as (
       select ge.id,
              sum(e.total_fg_time)::bigint as seconds
         from game_entries ge
         join ps5_activity_events e
           on e.user_id = ge.user_id
         join lateral (
           select t.name
             from playstation_titles t
            where t.platform = case
              when e.title_id like 'PPSA%' then 'ps5'
              when e.title_id like 'CUSA%' then 'ps4'
              else ''
            end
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
         ) t on regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
                regexp_replace(lower(t.name), '[^a-z0-9]+', '', 'g')
        where ge.user_id = $1
        group by ge.id
     )
     update game_entries ge
        set playtime_seconds = totals.seconds,
            hours = round(totals.seconds / 3600.0, 1),
            playtime_source = 'ps5',
            updated_at = now()
       from totals
      where ge.id = totals.id`,
    [userId],
  );
}

export async function ingestPs5Activity(
  sql: Sql,
  device: { id: string; userId: string },
  events: ActivityEventInput[],
): Promise<{ accepted: number; duplicates: number }> {
  let accepted = 0;
  let duplicates = 0;
  const insertedYears = new Set<number>();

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

    if (rows.length) {
      accepted += 1;
      if (event.totalFgTime > 0) {
        const dt = /^\d{4}-\d{2}-\d{2}$/.test(event.createdDate.trim())
          ? null
          : new Date(event.createdDate.trim());
        const yr = /^\d{4}-\d{2}-\d{2}$/.test(event.createdDate.trim())
          ? Number(event.createdDate.trim().slice(0, 4))
          : dt && !Number.isNaN(dt.getTime())
            ? Number(
                new Intl.DateTimeFormat("en-CA", {
                  timeZone: "Asia/Kolkata",
                  year: "numeric",
                }).format(dt),
              )
            : null;
        if (yr && Number.isInteger(yr) && yr >= 2000 && yr <= 2100) {
          insertedYears.add(yr);
        }
      }
    } else {
      duplicates += 1;
    }
  }

  await sql.query(
    `update ps5_devices set last_seen_at = now() where id = $1`,
    [device.id],
  );

  // Make actual PS5 playtime visible on the user's library entries.
  await syncPs5PlaytimeToLibrary(sql, device.userId);

  // Recalculate ONLY locked years that received brand-new session rows.
  // Duplicate uploads never trigger a recalculation; theme & saved artwork stay frozen.
  if (insertedYears.size > 0) {
    const { recalculateLockedWrappedYear } = await import(
      "./wrapped-snapshots.server"
    );
    for (const yr of insertedYears) {
      await recalculateLockedWrappedYear(sql, device.userId, yr);
    }
  }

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

function istDateExpression(col = "e.created_date"): string {
  return `case
    when ${col} ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}[T ]'
      then to_char((${col}::timestamptz at time zone 'Asia/Kolkata'), 'YYYY-MM-DD')
    when ${col} ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
      then ${col}
    else null
  end`;
}

function libraryGameJoin(alias: string): string {
  return `left join lateral (
    select ge.id,
           ge.catalog_id,
           ge.cover_url,
           ge.header_url
      from game_entries ge
     where ge.user_id = $1
       and regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
           regexp_replace(lower(${alias}.name), '[^a-z0-9]+', '', 'g')
     order by ge.updated_at desc
     limit 1
  ) lib on true`;
}

export async function getActivityDashboard(
  sql: Sql,
  userId: string,
  limit = 100,
  month?: string,
): Promise<ActivityDashboard> {
  const safeLimit = Math.min(200, Math.max(1, limit));
  const platform = platformExpression();
  const istDate = istDateExpression("e.created_date");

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
            count(distinct ${istDate})::bigint as days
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
            lib.catalog_id as "catalogId",
            lib.cover_url as "coverUrl",
            lib.header_url as "headerUrl"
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
            max(lib.catalog_id) as "catalogId",
            max(lib.cover_url) as "coverUrl",
            max(lib.header_url) as "headerUrl"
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
       ${libraryGameJoin("t")}
      where e.user_id = $1
      group by e.title_id
      order by sum(e.total_fg_time) desc, max(e.created_date) desc
      limit $2`,
    [userId, safeLimit],
  );

  const monthFilter = month ? `and substr(${istDate}, 1, 7) = $2` : "";
  const daily = await sql.query(
    `select ${istDate} as date,
            e.title_id as "titleId",
            max(t.name) as "titleName",
            sum(e.total_fg_time)::bigint as seconds,
            count(*)::bigint as sessions,
            max(t.platform) as platform,
            max(lib.catalog_id) as "catalogId",
            max(lib.cover_url) as "coverUrl",
            max(lib.header_url) as "headerUrl"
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
       ${libraryGameJoin("t")}
      where e.user_id = $1
        ${monthFilter}
      group by ${istDate}, e.title_id
      order by date desc, seconds desc
      limit 5000`,
    month ? [userId, month] : [userId],
  );

  const t = totals[0] ?? { seconds: 0, sessions: 0, games: 0, days: 0 };

  return {
    totals: {
      seconds: Number(t.seconds),
      sessions: Number(t.sessions),
      games: Number(t.games),
      days: Number(t.days),
    },
    recent: recent.map((row) => ({
      ...row,
      seconds: Number(row.seconds),
    })) as ActivityDashboard["recent"],
    games: games.map((row) => ({
      ...row,
      seconds: Number(row.seconds),
      sessions: Number(row.sessions),
    })) as ActivityDashboard["games"],
    daily: daily.map((row) => ({
      ...row,
      seconds: Number(row.seconds),
      sessions: Number(row.sessions),
    })) as ActivityDashboard["daily"],
  };
}
