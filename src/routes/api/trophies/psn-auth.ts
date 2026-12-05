import { createFileRoute } from "@tanstack/react-router";
import { psnAuthReportInput } from "@/lib/trophy-schema";
import { planPsnAuthWrite, type PsnCredentialClock } from "@/lib/psn-auth";

function isAuthorizedCron(request: Request): boolean {
  const configured = process.env.CRON_SECRET?.trim() ?? "";
  const supplied = request.headers.get("x-cron-secret")?.trim() ?? "";
  return !!configured && configured === supplied;
}

export const Route = createFileRoute("/api/trophies/psn-auth")({
  server: {
    handlers: {
      POST: async ({ request }) => {
        const { apiErrorResponse, apiJson } = await import(
          "@/lib/api-auth.server"
        );

        try {
          if (!isAuthorizedCron(request)) {
            return apiJson({ error: "Unauthorized" }, 401);
          }

          const parsed = psnAuthReportInput.safeParse(await request.json());
          if (!parsed.success) {
            return apiJson({ error: "Invalid PSN auth report" }, 400);
          }

          const { getSql } = await import("@/lib/db");
          const sql = await getSql();
          const existingRows = await sql<{
            credential_fingerprint: string | null;
            minted_at: string | null;
            expires_at: string | null;
          }>`
            select
              credential_fingerprint,
              minted_at::text as minted_at,
              expires_at::text as expires_at
            from psn_catalog_auth
            where id = true
          `;

          const stored = existingRows[0];
          const existing: PsnCredentialClock | null = stored
            ? {
                credentialFingerprint: stored.credential_fingerprint,
                mintedAt: stored.minted_at,
                expiresAt: stored.expires_at,
              }
            : null;
          const plan = planPsnAuthWrite(
            existing,
            {
              status: parsed.data.status,
              fingerprint: parsed.data.fingerprint.toLowerCase(),
              error: parsed.data.error,
            },
            new Date(),
          );

          if (plan.create) {
            await sql`
              insert into psn_catalog_auth (
                id,
                status,
                credential_fingerprint,
                minted_at,
                expires_at,
                last_ok_at,
                last_checked_at,
                last_error_at,
                last_error,
                updated_at
              ) values (
                true,
                ${plan.status},
                ${plan.credentialFingerprint},
                ${plan.mintedAt},
                ${plan.expiresAt},
                ${plan.status === "ok" ? new Date().toISOString() : null},
                now(),
                ${plan.status === "failed" ? new Date().toISOString() : null},
                ${plan.lastError},
                now()
              )
            `;
          } else if (plan.status === "failed") {
            await sql`
              update psn_catalog_auth
              set
                status = 'failed',
                last_checked_at = now(),
                last_error_at = now(),
                last_error = ${plan.lastError},
                updated_at = now()
              where id = true
            `;
          } else if (plan.resetClock) {
            await sql`
              update psn_catalog_auth
              set
                status = 'ok',
                credential_fingerprint = ${plan.credentialFingerprint},
                minted_at = ${plan.mintedAt},
                expires_at = ${plan.expiresAt},
                last_ok_at = now(),
                last_checked_at = now(),
                last_error_at = null,
                last_error = null,
                updated_at = now()
              where id = true
            `;
          } else {
            await sql`
              update psn_catalog_auth
              set
                status = 'ok',
                last_ok_at = now(),
                last_checked_at = now(),
                last_error_at = null,
                last_error = null,
                updated_at = now()
              where id = true
            `;
          }

          return apiJson({ ok: true });
        } catch (err) {
          return apiErrorResponse(err);
        }
      },
    },
  },
});
