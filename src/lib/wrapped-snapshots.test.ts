import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { before, describe, it } from "node:test";
import { fileURLToPath } from "node:url";
import { PGlite } from "@electric-sql/pglite";
import type { Sql } from "./db.ts";
import {
  activeStatsWrappedYear,
  localCalendarDate,
  lockDueWrappedSnapshots,
  mergeLockedSnapshotWithFresh,
  recalculateLockedWrappedYear,
  resolveWrappedResponse,
  sessionIstDate,
  sessionIstYear,
  shouldShowWrappedOnStats,
  wrappedDisplayTitle,
  wrappedWindowState,
} from "./wrapped-snapshots.server.ts";
import type { WrappedData } from "./wrapped-derived.ts";

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, "..", "..");

function wrap(pg: PGlite): Sql {
  const fn = (async (strings: TemplateStringsArray, ...values: unknown[]) => {
    const text = strings.reduce(
      (acc, chunk, idx) => acc + chunk + (idx < values.length ? `$${idx + 1}` : ""),
      "",
    );
    const res = await pg.query(text, values);
    return res.rows;
  }) as unknown as Sql;
  fn.query = async <T = Record<string, unknown>>(text: string, params?: unknown[]) => {
    const res = await pg.query<T>(text, params);
    return res.rows;
  };
  return fn;
}

describe("wrapped IST date window rules", () => {
  it("opens 15 Dec as 'Y so far', flips 1 Jan to 'Your Y Wrapped', locks 8 Jan 00:00 IST", () => {
    // 14 Dec 2026 23:59 IST == 2026-12-14T18:29:00Z
    const dec14 = localCalendarDate(new Date("2026-12-14T18:29:00Z"));
    assert.equal(dec14.isoDate, "2026-12-14");
    assert.equal(wrappedWindowState(2026, dec14), "not_ready");
    assert.equal(shouldShowWrappedOnStats("not_ready"), false);
    assert.equal(wrappedDisplayTitle(2026, "not_ready"), null);
    assert.equal(activeStatsWrappedYear(dec14), null);

    // 15 Dec 2026 00:00 IST == 2026-12-14T18:30:00Z
    const dec15 = localCalendarDate(new Date("2026-12-14T18:30:00Z"));
    assert.equal(dec15.isoDate, "2026-12-15");
    assert.equal(wrappedWindowState(2026, dec15), "so_far");
    assert.equal(shouldShowWrappedOnStats("so_far"), true);
    assert.equal(wrappedDisplayTitle(2026, "so_far"), "2026 so far");
    assert.equal(activeStatsWrappedYear(dec15), 2026);

    // 31 Dec 2026 23:59 IST == 2026-12-31T18:29:59Z
    const dec31 = localCalendarDate(new Date("2026-12-31T18:29:59Z"));
    assert.equal(dec31.isoDate, "2026-12-31");
    assert.equal(wrappedWindowState(2026, dec31), "so_far");
    assert.equal(wrappedDisplayTitle(2026, "so_far"), "2026 so far");
    assert.equal(activeStatsWrappedYear(dec31), 2026);

    // 1 Jan 2027 00:00 IST == 2026-12-31T18:30:00Z
    const jan1 = localCalendarDate(new Date("2026-12-31T18:30:00Z"));
    assert.equal(jan1.isoDate, "2027-01-01");
    assert.equal(wrappedWindowState(2026, jan1), "provisional");
    assert.equal(shouldShowWrappedOnStats("provisional"), true);
    assert.equal(wrappedDisplayTitle(2026, "provisional"), "Your 2026 Wrapped");
    assert.equal(activeStatsWrappedYear(jan1), 2026);

    // 7 Jan 2027 23:59 IST == 2027-01-07T18:29:59Z
    const jan7 = localCalendarDate(new Date("2027-01-07T18:29:59Z"));
    assert.equal(jan7.isoDate, "2027-01-07");
    assert.equal(wrappedWindowState(2026, jan7), "provisional");
    assert.equal(activeStatsWrappedYear(jan7), 2026);

    // 8 Jan 2027 00:00 IST == 2027-01-07T18:30:00Z
    const jan8 = localCalendarDate(new Date("2027-01-07T18:30:00Z"));
    assert.equal(jan8.isoDate, "2027-01-08");
    assert.equal(wrappedWindowState(2026, jan8), "locked");
    assert.equal(shouldShowWrappedOnStats("locked"), false);
    assert.equal(wrappedDisplayTitle(2026, "locked"), "Your 2026 Wrapped");
    assert.equal(activeStatsWrappedYear(jan8), null);
  });

  it("buckets UTC Z-suffixed PS5 sessions around IST midnight accurately", () => {
    assert.equal(sessionIstDate("2026-12-23T17:03:20.00Z"), "2026-12-23");
    assert.equal(sessionIstDate("2026-12-31T18:29:59.00Z"), "2026-12-31");
    assert.equal(sessionIstYear("2026-12-31T18:29:59.00Z"), 2026);
    assert.equal(sessionIstDate("2026-12-31T18:30:00.00Z"), "2027-01-01");
    assert.equal(sessionIstYear("2026-12-31T18:30:00.00Z"), 2027);
  });

  it("preserves saved titles, cover artwork, catalogIds, and theme on locked recalculation", () => {
    const base: WrappedData = {
      schema: 2,
      year: 2026,
      themeId: "wrap-2026",
      status: "locked",
      title: "Your 2026 Wrapped",
      profile: { name: "Yash", joinedYear: 2026, avatarAsset: "/avatars/a.png" },
      totals: { hours: 10, gamesPlayed: 1, newGamesTried: null, avgHoursPerActiveDay: 5 },
      topGames: [
        {
          rank: 1,
          title: "Astro Bot",
          hours: 10,
          pctOfTotal: 100,
          sessions: 2,
          coverUrl: "https://saved.example/astro-old.jpg",
          trophies: null,
          catalogId: "cat-astro-orig",
        },
      ],
      mosaicGames: [{ title: "Astro Bot", coverUrl: "https://saved.example/astro-old.jpg", catalogId: "cat-astro-orig" }],
      genres: [{ name: "Platformer", pct: 100, topGameCover: "https://saved.example/astro-old.jpg" }],
      rhythm: {
        daysPlayed: 2,
        longestStreak: 2,
        weekdayHours: [5, 5, 0, 0, 0, 0, 0],
        biggestDay: { date: "2026-12-20", hours: 5, game: "Astro Bot" },
        mostReturnedGame: { title: "Astro Bot", daysPlayed: 2 },
      },
      months: [
        { month: 12, hours: 10, gamesPlayed: 1, topGame: { title: "Astro Bot", hours: 10, coverUrl: "https://saved.example/astro-old.jpg" }, trophies: null },
      ],
      hallOfFame: [{ year: 2025, title: "Balatro", coverUrl: null, hours: 40, themeId: "wrap-2025" }],
      trophies: null,
      yearTheme: { glitchPattern: 0, accentOrder: [0, 1, 2] },
    };

    const fresh: WrappedData = {
      ...base,
      totals: { hours: 20, gamesPlayed: 1, newGamesTried: null, avgHoursPerActiveDay: 10 },
      topGames: [
        {
          ...base.topGames[0]!,
          hours: 20,
          sessions: 3,
          coverUrl: "https://edited.example/astro-new.jpg",
          catalogId: "cat-astro-renamed",
        },
      ],
      mosaicGames: [{ title: "Astro Bot", coverUrl: "https://edited.example/astro-new.jpg", catalogId: "cat-astro-renamed" }],
      genres: [{ name: "Platformer", pct: 100, topGameCover: "https://edited.example/astro-new.jpg" }],
      months: [
        { month: 12, hours: 20, gamesPlayed: 1, topGame: { title: "Astro Bot", hours: 20, coverUrl: "https://edited.example/astro-new.jpg" }, trophies: null },
      ],
      hallOfFame: [],
    };

    const merged = mergeLockedSnapshotWithFresh(base, fresh, "wrap-2026");
    assert.equal(merged.totals.hours, 20);
    assert.equal(merged.topGames[0]?.sessions, 3);
    assert.equal(merged.topGames[0]?.coverUrl, "https://saved.example/astro-old.jpg");
    assert.equal(merged.topGames[0]?.catalogId, "cat-astro-orig");
    assert.equal(merged.genres[0]?.topGameCover, "https://saved.example/astro-old.jpg");
    assert.equal(merged.months[0]?.topGame.coverUrl, "https://saved.example/astro-old.jpg");
    assert.equal(merged.themeId, "wrap-2026");
    assert.equal(merged.status, "locked");
    assert.equal(merged.hallOfFame.length, 1);
  });
});

describe("wrapped snapshots postgres integration (PGlite)", () => {
  let pg: PGlite;
  let sql: Sql;

  before(async () => {
    pg = new PGlite();
    await pg.waitReady;
    await pg.exec(`
      create table "user" (
        id text primary key,
        name text,
        image text,
        "createdAt" timestamptz not null default now()
      );
      create table ps5_devices (
        id text primary key,
        user_id text not null references "user"(id) on delete cascade,
        name text not null default 'PS5',
        token_hash text not null unique,
        created_at timestamptz not null default now(),
        last_seen_at timestamptz
      );
      create table ps5_activity_events (
        id bigserial primary key,
        user_id text not null references "user"(id) on delete cascade,
        device_id text not null references ps5_devices(id) on delete cascade,
        source_rowid bigint not null,
        title_id text not null,
        title_name text,
        created_date text not null,
        total_fg_time integer not null default 0,
        received_at timestamptz not null default now(),
        unique (device_id, source_rowid)
      );
      create table playstation_titles (
        platform text not null,
        title_id text not null,
        region text not null,
        name text not null,
        is_game boolean not null default true
      );
      create table game_entries (
        id serial primary key,
        user_id text not null,
        catalog_id text not null,
        title text not null,
        cover_url text,
        header_url text,
        genres text not null default '[]',
        started_at date,
        created_at timestamptz not null default now(),
        updated_at timestamptz not null default now(),
        unique (user_id, catalog_id)
      );
      create table game_trophies (
        platform text not null,
        title_id text not null,
        trophy_id integer not null,
        trophy_type text,
        trophy_name text,
        trophy_detail text,
        earned boolean not null default false,
        earned_at timestamptz
      );
      create table catalog_trophy_identities (
        catalog_id text not null,
        platform text not null,
        title_id text not null
      );
    `);
    await pg.exec(readFileSync(join(root, "migrations", "0022_wrapped_snapshots.sql"), "utf8"));
    sql = wrap(pg);

    await sql.query(`insert into "user" (id, name, "createdAt") values ('u1', 'Yash', '2025-01-01T00:00:00Z')`);
    await sql.query(`insert into ps5_devices (id, user_id, token_hash) values ('d1', 'u1', 'hash1')`);
    await sql.query(
      `insert into playstation_titles (platform, title_id, region, name, is_game) values
        ('ps5', 'PPSA10001', 'IN', 'Astro Bot', true),
        ('ps5', 'PPSA10002', 'IN', 'God of War', true)`,
    );
    await sql.query(
      `insert into game_entries (user_id, catalog_id, title, cover_url, genres) values
        ('u1', 'cat-1', 'Astro Bot', 'https://art.example/astro-v1.jpg', '["Platformer"]'),
        ('u1', 'cat-2', 'God of War', 'https://art.example/gow-v1.jpg', '["Action"]')`,
    );
    // 2026 session just before IST midnight (2026-12-31 23:59:59 IST)
    await sql.query(
      `insert into ps5_activity_events (user_id, device_id, source_rowid, title_id, title_name, created_date, total_fg_time)
       values ('u1', 'd1', 1, 'PPSA10001', 'Astro Bot', '2026-12-31T18:29:59.00Z', 7200)`,
    );
    // 2027 session right at IST midnight (2027-01-01 00:00:00 IST) -> MUST NOT count toward 2026!
    await sql.query(
      `insert into ps5_activity_events (user_id, device_id, source_rowid, title_id, title_name, created_date, total_fg_time)
       values ('u1', 'd1', 2, 'PPSA10002', 'God of War', '2026-12-31T18:30:00.00Z', 36000)`,
    );
  });

  it("omits empty years, shows '2026 so far' on 15 Dec, locks at 8 Jan 00:00 IST without app open, and handles late vs duplicate uploads & library edits", async () => {
    // 14 Dec 2026 IST -> hidden & not_ready
    const rDec14 = await resolveWrappedResponse(sql, "u1", {
      now: new Date("2026-12-14T18:00:00Z"),
    });
    assert.equal(rDec14.status, "not_ready");
    assert.equal(rDec14.showOnStats, false);
    assert.equal(rDec14.availableYears.length, 0);

    // 23 Dec 2026 IST -> '2026 so far', 2h (NOT 12h from the 2027 IST-midnight row!)
    const rDec23 = await resolveWrappedResponse(sql, "u1", {
      now: new Date("2026-12-23T12:00:00Z"),
    });
    assert.equal(rDec23.status, "so_far");
    assert.equal(rDec23.title, "2026 so far");
    assert.equal(rDec23.showOnStats, true);
    assert.equal(rDec23.data?.totals.hours, 2);
    // Empty year 2025 is omitted
    assert.deepEqual(rDec23.availableYears.map((y) => y.year), [2026]);

    // Scheduled lock runs at 8 Jan 2027 00:00 IST (2027-01-07T18:30:00Z) without opening app
    const lockRes = await lockDueWrappedSnapshots(sql, new Date("2027-01-07T18:30:00Z"));
    assert.equal(lockRes.locked, 1);

    const afterLock = await sql.query<{ status: string; locked_at: string | null; computed_at: string }>(
      `select status, locked_at::text as locked_at, computed_at::text as computed_at from wrapped_snapshots where user_id = 'u1' and year = 2026`,
    );
    assert.equal(afterLock[0]?.status, "locked");
    assert.ok(afterLock[0]?.locked_at);

    // Library edit AFTER locking must NOT alter locked snapshot
    await sql.query(
      `update game_entries set cover_url = 'https://art.example/astro-EDITED.jpg' where user_id = 'u1' and catalog_id = 'cat-1'`,
    );
    const rAfterEdit = await resolveWrappedResponse(sql, "u1", {
      year: 2026,
      now: new Date("2027-02-01T12:00:00Z"),
    });
    assert.equal(rAfterEdit.status, "locked");
    assert.equal(rAfterEdit.showOnStats, false);
    assert.equal(rAfterEdit.data?.topGames[0]?.coverUrl, "https://art.example/astro-v1.jpg");

    // Duplicate upload (same device_id + source_rowid) must NOT change locked snapshot
    const dupRes = await sql.query(
      `insert into ps5_activity_events (user_id, device_id, source_rowid, title_id, title_name, created_date, total_fg_time)
       values ('u1', 'd1', 1, 'PPSA10001', 'Astro Bot', '2026-12-31T18:29:59.00Z', 99999)
       on conflict (device_id, source_rowid) do nothing
       returning id`,
    );
    assert.equal(dupRes.length, 0);

    // Brand-new late session in locked year 2026 (God of War, 5h -> becomes new #1!)
    await sql.query(
      `insert into ps5_activity_events (user_id, device_id, source_rowid, title_id, title_name, created_date, total_fg_time)
       values ('u1', 'd1', 3, 'PPSA10002', 'God of War', '2026-12-20T10:00:00.00Z', 18000)`,
    );
    const recalced = await recalculateLockedWrappedYear(
      sql,
      "u1",
      2026,
      new Date("2027-02-01T12:00:00Z"),
    );
    assert.equal(recalced, true);

    const rAfterLate = await resolveWrappedResponse(sql, "u1", {
      year: 2026,
      now: new Date("2027-02-01T12:00:00Z"),
    });
    assert.equal(rAfterLate.status, "locked");
    // Late sync NEVER brings the Stats card back!
    assert.equal(rAfterLate.showOnStats, false);
    assert.equal(rAfterLate.data?.totals.hours, 7);
    assert.equal(rAfterLate.data?.topGames[0]?.title, "God of War");
    // Astro Bot already existed in the locked snapshot -> saved artwork preserved!
    const astro = rAfterLate.data?.topGames.find((g) => g.title === "Astro Bot");
    assert.equal(astro?.coverUrl, "https://art.example/astro-v1.jpg");
    assert.equal(rAfterLate.themeId, "wrap-2026");

    // On 15 Dec 2027 IST, 2027 opens as '2027 so far' with 2026 in Through the years only
    const r2027 = await resolveWrappedResponse(sql, "u1", {
      now: new Date("2027-12-15T00:00:00Z"),
    });
    assert.equal(r2027.year, 2027);
    assert.equal(r2027.title, "2027 so far");
    assert.equal(r2027.showOnStats, true);
    assert.equal(r2027.data?.totals.hours, 10);
    assert.deepEqual(r2027.data?.hallOfFame.map((h) => h.year), [2026]);
    assert.deepEqual(r2027.availableYears.map((y) => y.year), [2027, 2026]);
  });

  it("aligns migration 0023 started_at backfill to IST without touching finished_at", async () => {
    await pg.exec(`alter table game_entries add column if not exists finished_at date`);
    await sql.query(
      `update game_entries set started_at = '2026-12-31', finished_at = '2027-02-14' where user_id = 'u1' and catalog_id = 'cat-2'`,
    );
    await pg.exec(readFileSync(join(root, "migrations", "0023_ist_session_dates.sql"), "utf8"));
    const rows = await sql.query<{ started_at: string | null; finished_at: string | null }>(
      `select started_at::text as started_at, finished_at::text as finished_at
         from game_entries where user_id = 'u1' and catalog_id = 'cat-2'`,
    );
    // Earliest God of War session is 2026-12-20T10:00:00Z -> 2026-12-20 IST;
    // check Astro Bot (2026-12-31T18:29:59Z -> 2026-12-31 IST) and finished_at preserved!
    assert.equal(rows[0]?.started_at, "2026-12-20");
    assert.equal(rows[0]?.finished_at, "2027-02-14");

    // Verify helper directly across IST midnight
    const check = await sql.query<{ d1: string; d2: string }>(
      `select savestate_ist_date('2026-12-31T18:29:59.00Z')::text as d1,
              savestate_ist_date('2026-12-31T18:30:00.00Z')::text as d2`,
    );
    assert.equal(check[0]?.d1, "2026-12-31");
    assert.equal(check[0]?.d2, "2027-01-01");
  });
});
