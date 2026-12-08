import { createFileRoute } from "@tanstack/react-router";
import { linkPs5TitleInput } from "@/lib/activity-schema";

export const Route = createFileRoute("/api/activity/link")({
  server: {
    handlers: {
      POST: async ({ request }) => {
        const { requireApiUser, apiErrorResponse, apiJson } = await import(
          "@/lib/api-auth.server"
        );
        try {
          const userId = await requireApiUser(request);
          const parsed = linkPs5TitleInput.safeParse(await request.json());
          if (!parsed.success) {
            return apiJson({ error: "Invalid link payload" }, 400);
          }

          const { getSql } = await import("@/lib/db");
          const { setPs5TitleLink } = await import("@/lib/activity.server");
          const { canonicalCatalogId } = await import(
            "@/lib/trophy-read.server"
          );

          const result = await setPs5TitleLink(await getSql(), userId, {
            ...parsed.data,
            catalogId: canonicalCatalogId(parsed.data.catalogId),
            previousCatalogId: parsed.data.previousCatalogId
              ? canonicalCatalogId(parsed.data.previousCatalogId)
              : null,
          });
          return apiJson(result);
        } catch (err) {
          return apiErrorResponse(err);
        }
      },
    },
  },
});
