import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";
import { authMiddleware } from "@/lib/auth/middleware";
import {
  addCustomGameInput,
  addToLibraryInput,
  listLibraryInput,
  relinkEntryInput,
  updateEntryInput,
} from "@/lib/library-schema";
import type {
  CatalogDetails,
  CatalogGame,
  FeaturedRail,
  LibraryPage,
  LibrarySnapshot,
} from "@/lib/types";

export const CATALOG_GAME_REL = "rel-21";
export const CATALOG_GAME_STALE_MS = 24 * 60 * 60_000;
export const RELATED_STALE_MS = 7 * 24 * 60 * 60_000;
export const FEATURED_REL = "rel-20";
export const FEATURED_STALE_MS = 30 * 60_000;
export const BECAUSE_STALE_MS = 2 * 24 * 60 * 60_000;
export const SEARCH_STALE_MS = 10 * 60_000;

export function catalogGameQueryKey(catalogId: string) {
  return ["catalog-game", catalogId, CATALOG_GAME_REL] as const;
}

async function catalogGet<T>(url: string, signal?: AbortSignal): Promise<T> {
  const res = await fetch(url, {
    signal,
    headers: { Accept: "application/json" },
  });
  if (res.status === 429) throw new Error("Too many requests");
  if (!res.ok) throw new Error("Catalog request failed");
  return (await res.json()) as T;
}

export function searchGames(q: string, signal?: AbortSignal): Promise<CatalogGame[]> {
  const query = q.trim();
  if (query.length < 2) return Promise.resolve([]);
  return catalogGet<CatalogGame[]>(
    `/api/catalog/search?q=${encodeURIComponent(query)}`,
    signal,
  );
}

export function getCatalogGame(id: string, signal?: AbortSignal): Promise<CatalogDetails | null> {
  return catalogGet<CatalogDetails | null>(
    `/api/catalog/game?id=${encodeURIComponent(id)}&rel=21`,
    signal,
  );
}

export function getCatalogRelated(id: string, signal?: AbortSignal): Promise<FeaturedRail[]> {
  return catalogGet<FeaturedRail[]>(
    `/api/catalog/game/related?id=${encodeURIComponent(id)}&rel=21`,
    signal,
  );
}

export function getFeaturedRails(signal?: AbortSignal): Promise<FeaturedRail[]> {
  return catalogGet<FeaturedRail[]>(`/api/catalog/featured?rel=20`, signal);
}

export function getBecauseRail(
  seeds: Array<{
    catalogId: string;
    title?: string;
    favorite?: boolean;
    status?: string;
    score?: number | null;
  }>,
  signal?: AbortSignal,
): Promise<FeaturedRail> {
  const rows = seeds.filter((row) => row.catalogId).slice(0, 8);
  if (rows.length < 1) {
    return Promise.resolve({ id: "recommended", title: "Recommended", games: [] });
  }
  const params = new URLSearchParams({
    seeds: rows.map((row) => row.catalogId).join(","),
    names: rows.map((row) => row.title ?? "").join("|"),
    status: rows.map((row) => row.status ?? "beaten").join(","),
    fav: rows.map((row) => (row.favorite ? "1" : "0")).join(","),
    score: rows.map((row) => (row.score == null ? "" : String(row.score))).join(","),
  });
  return catalogGet<FeaturedRail>(`/api/catalog/because?${params}`, signal);
}

export type TrophyCounts = { earned: number; total: number };

export type TrophyGameProgress = {
  gameId: number;
  catalogId: string | null;
  title: string;
  coverUrl: string | null;
  headerUrl: string | null;
  platform: "ps4" | "ps5";
  titleId: string;
  total: number;
  earned: number;
  percentage: number;
  platinum: TrophyCounts;
  gold: TrophyCounts;
  silver: TrophyCounts;
  bronze: TrophyCounts;
  lastEarnedAt: string | null;
};

export type TrophySummary = {
  total: number;
  earned: number;
  platinum: number;
  gold: number;
  silver: number;
  bronze: number;
  percentage: number;
  games: number;
};

export type TrophyProgressResponse = {
  summary: TrophySummary;
  games: TrophyGameProgress[];
};

export type TrophyRow = {
  trophy_id: number;
  trophy_type: string | null;
  trophy_name: string | null;
  trophy_detail: string | null;
  trophy_icon_url: string | null;
  trophy_hidden: boolean | null;
  earned: boolean;
  earned_at: string | null;
};

export type GameTrophyProgressResult =
  | { found: false }
  | {
      found: true;
      catalogId: string;
      titleId: string;
      titleName: string;
      coverUrl: string | null;
      headerUrl: string | null;
      platform: "ps4" | "ps5";
      total: number;
      earned: number;
      percentage: number;
      platinum: TrophyCounts;
      gold: TrophyCounts;
      silver: TrophyCounts;
      bronze: TrophyCounts;
      trophies: TrophyRow[];
    };

export function getTrophyProgress(signal?: AbortSignal): Promise<TrophyProgressResponse> {
  return catalogGet<TrophyProgressResponse>(`/api/trophies/list`, signal);
}

export function getGameTrophyProgress(
  catalogId: string,
  signal?: AbortSignal,
): Promise<GameTrophyProgressResult> {
  return catalogGet<GameTrophyProgressResult>(
    `/api/trophies/game?catalogId=${encodeURIComponent(catalogId)}`,
    signal,
  );
}

export const listLibrary = createServerFn({ method: "GET" })
  .middleware([authMiddleware])
  .validator(listLibraryInput)
  .handler(async ({ context, data }): Promise<LibraryPage> => {
    const { getSql } = await import("@/lib/db");
    const { listLibraryPage } = await import("@/lib/library.server");
    return listLibraryPage(await getSql(), context.userId, {
      cursor: data.cursor ?? null,
      limit: data.limit ?? 50,
    });
  });

export const addToLibrary = createServerFn({ method: "POST" })
  .middleware([authMiddleware])
  .validator(addToLibraryInput)
  .handler(async ({ context, data }) => {
    const { getSql } = await import("@/lib/db");
    const { addToLibraryRow } = await import("@/lib/library.server");
    return addToLibraryRow(await getSql(), context.userId, data);
  });

export const addCustomGame = createServerFn({ method: "POST" })
  .middleware([authMiddleware])
  .validator(addCustomGameInput)
  .handler(async ({ context, data }) => {
    const { getSql } = await import("@/lib/db");
    const { addCustomGameRow } = await import("@/lib/library.server");
    return addCustomGameRow(await getSql(), context.userId, data);
  });

export const updateEntry = createServerFn({ method: "POST" })
  .middleware([authMiddleware])
  .validator(updateEntryInput)
  .handler(async ({ context, data }) => {
    const { getSql } = await import("@/lib/db");
    const { updateEntryRow } = await import("@/lib/library.server");
    return updateEntryRow(await getSql(), context.userId, data);
  });

export const relinkEntry = createServerFn({ method: "POST" })
  .middleware([authMiddleware])
  .validator(relinkEntryInput)
  .handler(async ({ context, data }) => {
    const { getSql } = await import("@/lib/db");
    const { relinkEntryRow } = await import("@/lib/library.server");
    const { canonicalCatalogId } = await import("@/lib/trophy-read.server");
    const sql = await getSql();
    const canonicalId = canonicalCatalogId(data.catalogId);
    const { entry, previousCatalogId } = await relinkEntryRow(
      sql,
      context.userId,
      { ...data, catalogId: canonicalId },
    );
    if (previousCatalogId !== canonicalId) {
      await sql.query(
        `update ps5_title_links
            set catalog_id = $1,
                title = $2,
                cover_url = $3,
                header_url = $4,
                updated_at = now()
          where user_id = $5 and catalog_id = $6`,
        [
          canonicalId,
          data.snapshot.title,
          data.snapshot.coverUrl,
          data.snapshot.headerUrl,
          context.userId,
          previousCatalogId,
        ],
      );
      await sql.query(
        `update catalog_trophy_identities
            set catalog_id = $1,
                updated_at = now()
          where catalog_id = $2
            and not exists (
              select 1 from catalog_trophy_identities c2
               where c2.catalog_id = $1
                 and c2.platform = catalog_trophy_identities.platform
                 and c2.title_id = catalog_trophy_identities.title_id
            )`,
        [canonicalId, previousCatalogId],
      );
    }
    return entry;
  });

export const removeEntry = createServerFn({ method: "POST" })
  .middleware([authMiddleware])
  .validator(z.object({ id: z.number().int() }))
  .handler(async ({ context, data }) => {
    const { getSql } = await import("@/lib/db");
    const { removeEntryRow } = await import("@/lib/library.server");
    return removeEntryRow(await getSql(), context.userId, data.id);
  });

export function snapshotFromDetails(details: {
  title: string;
  coverUrl: string | null;
  headerUrl: string | null;
  summary?: string | null;
  releaseDate?: string | null;
  platforms: string[];
  genres?: string[];
  metacritic: number | null;
  developers?: string[];
  publishers?: string[];
  screenshots?: string[];
}): LibrarySnapshot {
  return {
    title: details.title,
    coverUrl: details.coverUrl,
    headerUrl: details.headerUrl,
    summary: details.summary ?? null,
    releaseDate: details.releaseDate ?? null,
    platforms: details.platforms,
    genres: details.genres ?? [],
    metacritic: details.metacritic,
    developers: details.developers ?? [],
    publishers: details.publishers ?? [],
    screenshots: details.screenshots ?? [],
  };
}
