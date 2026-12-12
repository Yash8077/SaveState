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
          const year = rawYear ? Number(rawYear) : 2026;
          if (!Number.isInteger(year) || year < 2000 || year > 2100) {
            return apiJson({ error: "Invalid year" }, 400);
          }
          const { getSql } = await import("@/lib/db");
          const { buildWrappedForUser } = await import("@/lib/wrapped.server");
          return apiJson(await buildWrappedForUser(await getSql(), userId, year));
        } catch (err) {
          return apiErrorResponse(err);
        }
      },
    },
  },
});
