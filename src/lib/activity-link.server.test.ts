import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { before, describe, it } from "node:test";
import { PGlite } from "@electric-sql/pglite";
import {
  getActivityDashboard,
  setPs5TitleLink,
} from "./activity.server.ts";
import { addToLibraryRow } from "./library.server.ts";
import type { LibrarySnapshot } from "./types.ts";

const root = join(dirname(fileURLToPath(import.meta.url)), "../..");

type Sql = Parameters<typeof setPs5TitleLink>[0];

function wrap(pg: PGlite): Sql {
  const run = async <T>(text: string, params: unknown[] = []) => {
    const result = await pg.query<T>(text, params);
    return result.rows;
  };
  const sql = (async <T>(
    strings: TemplateStringsArray,
    ...values: unknown[]
  ): Promise<T[]> => {
    let text = strings[0];
    for (let i = 0; i < values.length; i += 1) {
      text += `$${i + 1}${strings[i + 1]}`;
    }
    return run<T>(text, values);
  }) as unknown as Sql;
  sql.query = run;
  return sql;
}

const snapshot: LibrarySnapshot = {
  title: "Tekken 8",
  coverUrl: "https://example.com/tekken8-cover.jpg",
  headerUrl: "https://example.com/tekken8-header.jpg",
  summary: null,
  releaseDate: null,
  platforms: ["PlayStation 5"],
  genres: ["Fighting"],
  metacritic: 90,
  developers: ["Bandai Namco"],
  publishers: ["Bandai Namco"],
  screenshots: [],
};

describe("PS5 title link overrides", () => {
  let sql: Sql;

  before(async () => {
    const pg = new PGlite();
    await pg.waitReady;
    for (const name of [
      "0001_auth.sql",
      "0002_game_entries.sql",
      "0003_game_entries_jsonb.sql",
      "0008_ps5_activity.sql",
      "0010_playstation_titles.sql",
      "0011_ps5_playtime.sql",
      "0016_trophy_identity_maps.sql",
      "0022_ps5_title_links.sql",
    ]) {
      await pg.exec(readFileSync(join(root, "migrations", name), "utf8"));
    }
    sql = wrap(pg);

    await sql.query(
      `insert into "user" ("id", "name", "email", "emailVerified")
       values ('user-1', 'Tester', 'tester@example.com', true)`,
    );
    await sql.query(
      `insert into ps5_devices (id, user_id, name, token_hash)
       values ('dev-1', 'user-1', 'PS5', 'hash-1')`,
    );
    await sql.query(
      `insert into playstation_titles (platform, title_id, name, region, is_game)
       values ('ps5', 'PPSA10595', 'TEKKEN™8', 'IN', true)`,
    );
    await sql.query(
      `insert into ps5_activity_events
        (user_id, device_id, source_rowid, title_id, title_name, created_date, total_fg_time)
       values ('user-1', 'dev-1', 1, 'PPSA10595', 'TEKKEN™8', '2026-12-08T10:00:00Z', 7200)`,
    );
  });

  it("overrides a wrong catalog link, updates trophy identity, and syncs playtime", async () => {
    // Seed a wrong catalog identity and library entry for the right game.
    await sql.query(
      `insert into catalog_trophy_identities (catalog_id, platform, title_id, resolver_version)
       values ('igdb_wrong', 'ps5', 'PPSA10595', 2)`,
    );
    await addToLibraryRow(sql, "user-1", {
      catalogId: "igdb_tekken8",
      status: "playing",
      snapshot,
    });

    await setPs5TitleLink(sql, "user-1", {
      platform: "ps5",
      titleId: "PPSA10595",
      titleName: "TEKKEN™8",
      previousCatalogId: "igdb_wrong",
      catalogId: "igdb_tekken8",
      title: "Tekken 8",
      coverUrl: snapshot.coverUrl,
      headerUrl: snapshot.headerUrl,
    });

    const dashboard = await getActivityDashboard(sql, "user-1");
    assert.equal(dashboard.games[0]?.catalogId, "igdb_tekken8");
    assert.equal(dashboard.games[0]?.linkedTitle, "Tekken 8");
    assert.equal(dashboard.games[0]?.coverUrl, snapshot.coverUrl);

    const identities = await sql.query<{ catalog_id: string }>(
      `select catalog_id from catalog_trophy_identities
        where platform = 'ps5' and title_id = 'PPSA10595'`,
    );
    assert.deepEqual(
      identities.map((r) => r.catalog_id),
      ["igdb_tekken8"],
    );

    const entryRows = await sql.query<{ hours: number; playtime_source: string }>(
      `select hours, playtime_source from game_entries
        where user_id = 'user-1' and catalog_id = 'igdb_tekken8'`,
    );
    assert.equal(entryRows[0]?.hours, 2);
    assert.equal(entryRows[0]?.playtime_source, "ps5");

    // Re-linking again replaces the previous explicit link cleanly.
    await setPs5TitleLink(sql, "user-1", {
      platform: "ps5",
      titleId: "PPSA10595",
      titleName: "TEKKEN™8",
      previousCatalogId: "igdb_tekken8",
      catalogId: "igdb_tekken8_alt",
      title: "Tekken 8 Alt",
      coverUrl: "https://example.com/alt.jpg",
      headerUrl: null,
    });

    const afterSecond = await getActivityDashboard(sql, "user-1");
    assert.equal(afterSecond.games[0]?.catalogId, "igdb_tekken8_alt");
    assert.equal(afterSecond.games[0]?.linkedTitle, "Tekken 8 Alt");
    assert.equal(afterSecond.games[0]?.coverUrl, "https://example.com/alt.jpg");
  });
});
