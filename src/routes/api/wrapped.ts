import { createFileRoute } from "@tanstack/react-router";

export const Route = createFileRoute("/api/wrapped")({
  server: {
    handlers: {
      GET: async ({ request }) => {
        const { requireApiUser, apiErrorResponse, apiJson } = await import(
          "@/lib/api-auth.server"
        );
        try {
          const userId = await requireApiUser(request);
          const url = new URL(request.url);
          const rawYear = url.searchParams.get("year");
          const tz = url.searchParams.get("tz");
          let year: number | null = null;
          if (rawYear !== null && rawYear !== "") {
            year = Number(rawYear);
            if (!Number.isInteger(year) || year < 2000 || year > 2100) {
              return apiJson({ error: "Invalid year" }, 400);
            }
          }
          const { getSql } = await import("@/lib/db");
          const { resolveWrappedResponse } = await import(
            "@/lib/wrapped-snapshots.server"
          );
          const payload = await resolveWrappedResponse(await getSql(), userId, {
            year,
            timeZone: tz,
          });
          return apiJson(payload);
        } catch (err) {
          return apiErrorResponse(err);
        }
      },
    },
  },
});
