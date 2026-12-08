import { describe, it, before } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { PGlite } from "@electric-sql/pglite";
import {
  addCustomGameRow,
  addToLibraryRow,
  listLibraryPage,
  relinkEntryRow,
  removeEntryRow,
  resolveFinishedAt,
  updateEntryRow,
  utcToday,
} from "./library.server.ts";
import type { LibrarySnapshot } from "./types.ts";

const root = join(dirname(fileURLToPath(import.meta.url)), "../..");

type QuerySql = Parameters<typeof listLibraryPage>[0];

function wrap(pg: PGlite): QuerySql {
  const run = async <T>(text: string, params: unknown[] = []) => {
    const result = await pg.query<T>(text, params);
    return result.rows;
  };
  const sql = (async () => {
    throw new Error("tagged template not used in these tests");
  }) as unknown as QuerySql;
  sql.query = run;
  return sql;
}

const snapshot: LibrarySnapshot = {
  title: "ELDEN RING",
  coverUrl: "https://example.com/cover.jpg",
  headerUrl: "https://example.com/header.jpg",
  summary: "A dark fantasy.",
  releaseDate: "25 Feb 2022",
  platforms: ["Windows", "PlayStation"],
  genres: ["RPG", "Action"],
  metacritic: 96,
  developers: ["FromSoftware"],
  publishers: ["Bandai Namco"],
  screenshots: ["https://example.com/s1.jpg"],
};

describe("library CRUD against PGLite", () => {
  let sql: QuerySql;

  before(async () => {
    const pg = new PGlite();
    await pg.waitReady;
    for (const name of [
      "0002_game_entries.sql",
      "0003_game_entries_jsonb.sql",
      "0004_igdb_token_cache.sql",
    ]) {
      await pg.exec(readFileSync(join(root, "migrations", name), "utf8"));
    }
    sql = wrap(pg);
  });

  it("inserts jsonb arrays and reads them back as arrays", async () => {
    const entry = await addToLibraryRow(sql, "user-a", {
      catalogId: "steam_1245620",
      status: "playing",
      snapshot,
    });
    assert.equal(entry.catalogId, "steam_1245620");
    assert.equal(entry.status, "playing");
    assert.deepEqual(entry.platforms, ["Windows", "PlayStation"]);
    assert.deepEqual(entry.genres, ["RPG", "Action"]);
    assert.deepEqual(entry.developers, ["FromSoftware"]);
    assert.deepEqual(entry.publishers, ["Bandai Namco"]);
    assert.deepEqual(entry.screenshots, ["https://example.com/s1.jpg"]);
  });

  it("upserts on (user_id, catalog_id) without duplicating the row", async () => {
    const updated = await addToLibraryRow(sql, "user-a", {
      catalogId: "steam_1245620",
      status: "playing",
      snapshot: { ...snapshot, title: "ELDEN RING (updated)", genres: ["RPG"] },
    });
    assert.equal(updated.title, "ELDEN RING (updated)");
    assert.deepEqual(updated.genres, ["RPG"]);
    const page = await listLibraryPage(sql, "user-a", { limit: 50 });
    assert.equal(
      page.items.filter((e) => e.catalogId === "steam_1245620").length,
      1,
    );
  });

  it("scopes rows per user", async () => {
    await addToLibraryRow(sql, "user-b", {
      catalogId: "steam_1245620",
      snapshot: { ...snapshot, title: "B's copy" },
    });
    const a = await listLibraryPage(sql, "user-a", { limit: 50 });
    const b = await listLibraryPage(sql, "user-b", { limit: 50 });
    assert.ok(a.items.every((e) => e.title !== "B's copy"));
    assert.equal(b.items[0]?.title, "B's copy");
    assert.equal(b.items[0]?.status, "playing");
  });

  it("saves start and end dates on first add", async () => {
    const entry = await addToLibraryRow(sql, "user-dates", {
      catalogId: "igdb_1942",
      status: "playing",
      snapshot,
      startedAt: "2024-03-01",
      finishedAt: "2024-03-20",
      score: 9,
      favorite: true,
    });
    assert.equal(entry.startedAt, "2024-03-01");
    assert.equal(entry.finishedAt, "2024-03-20");
    assert.equal(entry.score, 9);
    assert.equal(entry.favorite, true);
  });

  it("saves hours on first add", async () => {
    const entry = await addToLibraryRow(sql, "user-hours", {
      catalogId: "steam_730",
      status: "playing",
      snapshot,
      hours: 12.5,
    });
    assert.equal(entry.hours, 12.5);
  });

  it("updates, paginates with (updated_at, id) cursors, and deletes", async () => {
    const custom = await addCustomGameRow(sql, "user-a", {
      title: "Custom Quest",
      status: "backlog",
      notes: "homebrew",
    });
    const patched = await updateEntryRow(sql, "user-a", {
      id: custom.id,
      status: "beaten",
      score: 8,
      hours: 12,
      favorite: true,
      notes: "done",
    });
    assert.equal(patched.status, "beaten");
    assert.equal(patched.finishedAt, utcToday());
    assert.equal(patched.score, 8);
    assert.equal(patched.hours, 12);
    assert.equal(patched.favorite, true);
    assert.equal(patched.notes, "done");

    const dated = await updateEntryRow(sql, "user-a", {
      id: custom.id,
      startedAt: "2024-01-15T00:00:00.000Z",
      finishedAt: "2024-02-01",
    });
    assert.equal(dated.startedAt, "2024-01-15");
    assert.equal(dated.finishedAt, "2024-02-01");

    await addCustomGameRow(sql, "user-a", { title: "Third" });

    const first = await listLibraryPage(sql, "user-a", { limit: 2 });
    assert.equal(first.items.length, 2);
    assert.ok(first.nextCursor);

    const second = await listLibraryPage(sql, "user-a", {
      cursor: first.nextCursor,
      limit: 2,
    });
    assert.ok(second.items.length >= 1);
    const overlap = first.items.filter((a) =>
      second.items.some((b) => b.id === a.id),
    );
    assert.equal(overlap.length, 0);

    await removeEntryRow(sql, "user-a", custom.id);
    await assert.rejects(
      () => removeEntryRow(sql, "user-a", custom.id),
      /Game not found/,
    );
    await assert.rejects(
      () => updateEntryRow(sql, "user-b", { id: first.items[0]!.id, score: 1 }),
      /Game not found/,
    );
  });

  it("stamps today when adding a game as beaten without a date", async () => {
    const entry = await addToLibraryRow(sql, "user-beaten-add", {
      catalogId: "igdb_beaten_add",
      status: "beaten",
      snapshot,
    });
    assert.equal(entry.finishedAt, utcToday());
  });

  it("keeps a user beaten date and does not restamp later edits", async () => {
    const entry = await addToLibraryRow(sql, "user-beaten", {
      catalogId: "igdb_beaten_1",
      status: "playing",
      snapshot,
    });
    const marked = await updateEntryRow(sql, "user-beaten", {
      id: entry.id,
      status: "beaten",
      finishedAt: "2024-06-02",
    });
    assert.equal(marked.finishedAt, "2024-06-02");

    const hoursOnly = await updateEntryRow(sql, "user-beaten", {
      id: entry.id,
      hours: 40,
    });
    assert.equal(hoursOnly.status, "beaten");
    assert.equal(hoursOnly.finishedAt, "2024-06-02");
    assert.equal(hoursOnly.hours, 40);
  });

  it("relinks an entry to a new catalog game while keeping log fields", async () => {
    const created = await addCustomGameRow(sql, "user-relink", {
      title: "TEKKEN™8",
      status: "playing",
      notes: "Ranked grind",
    });
    await updateEntryRow(sql, "user-relink", {
      id: created.id,
      score: 9,
      hours: 12.5,
      favorite: true,
    });
    const relinked = await relinkEntryRow(sql, "user-relink", {
      id: created.id,
      catalogId: "igdb_25000",
      snapshot: { ...snapshot, title: "Tekken 8" },
    });
    assert.equal(relinked.previousCatalogId, created.catalogId);
    assert.equal(relinked.entry.catalogId, "igdb_25000");
    assert.equal(relinked.entry.title, "Tekken 8");
    assert.equal(relinked.entry.score, 9);
    assert.equal(relinked.entry.hours, 12.5);
    assert.equal(relinked.entry.favorite, true);
    assert.equal(relinked.entry.notes, "Ranked grind");

    await addToLibraryRow(sql, "user-relink", {
      catalogId: "igdb_99999",
      status: "backlog",
      snapshot: { ...snapshot, title: "Other Game" },
    });
    await assert.rejects(
      () =>
        relinkEntryRow(sql, "user-relink", {
          id: created.id,
          catalogId: "igdb_99999",
          snapshot: { ...snapshot, title: "Other Game" },
        }),
      (err: Error & { status?: number }) => err.status === 409,
    );
  });

  it("does not overwrite an existing beaten date on library upsert", async () => {
    await addToLibraryRow(sql, "user-beaten-upsert", {
      catalogId: "igdb_beaten_2",
      status: "beaten",
      snapshot,
      finishedAt: "2023-11-04",
    });
    const again = await addToLibraryRow(sql, "user-beaten-upsert", {
      catalogId: "igdb_beaten_2",
      status: "beaten",
      snapshot: { ...snapshot, title: "Kept date" },
    });
    assert.equal(again.title, "Kept date");
    assert.equal(again.finishedAt, "2023-11-04");
  });
});

describe("resolveFinishedAt", () => {
  it("stamps today the first time a game is marked beaten", () => {
    assert.equal(
      resolveFinishedAt({
        nextStatus: "beaten",
        prevStatus: "playing",
        prevFinished: null,
      }),
      utcToday(),
    );
  });

  it("keeps a date the user picked on first beaten", () => {
    assert.equal(
      resolveFinishedAt({
        nextStatus: "beaten",
        prevStatus: "playing",
        prevFinished: null,
        incomingFinished: "2022-12-25",
      }),
      "2022-12-25",
    );
  });

  it("does not change an existing beaten date on later patches", () => {
    assert.equal(
      resolveFinishedAt({
        nextStatus: "beaten",
        prevStatus: "beaten",
        prevFinished: "2022-12-25",
      }),
      undefined,
    );
  });

  it("lets the user clear a beaten date after the first mark", () => {
    assert.equal(
      resolveFinishedAt({
        nextStatus: "beaten",
        prevStatus: "beaten",
        prevFinished: "2022-12-25",
        incomingFinished: null,
      }),
      null,
    );
  });
});

describe("ps5 session date migration", () => {
  it("stops writing last session onto finished_at", () => {
    const sql = readFileSync(
      join(root, "migrations", "0020_beaten_date_not_last_session.sql"),
      "utf8",
    );
    assert.equal(/finished_at\s*=/.test(sql), false);
    assert.match(sql, /started_at = /);
  });
});
