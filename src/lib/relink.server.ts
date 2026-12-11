import type { Sql } from "./db.ts";
import { relinkEntryRow, type RelinkEntryInput } from "./library.server.ts";
import { canonicalCatalogId } from "./trophy-read.server.ts";

/**
 * Re-links a user's library entry to a different catalog game while keeping
 * its log fields, and carries over any explicit PS5/trophy links from the old id.
 */
export async function relinkLibraryEntryWithSideEffects(
  sql: Sql,
  userId: string,
  data: RelinkEntryInput,
) {
  const canonicalId = canonicalCatalogId(data.catalogId);
  const { entry, previousCatalogId } = await relinkEntryRow(sql, userId, {
    ...data,
    catalogId: canonicalId,
  });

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
        userId,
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
}
