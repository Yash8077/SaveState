import { createFileRoute } from "@tanstack/react-router";

const workflow =
  "https://api.github.com/repos/Yash8077/SaveState/actions/workflows/sync-playstation-trophies.yml";

type CatalogRunStatus =
  | "unconfigured"
  | "none"
  | "queued"
  | "in_progress"
  | "success"
  | "failure"
  | "cancelled";

type CatalogRun = {
  configured: boolean;
  status: CatalogRunStatus;
  htmlUrl: string | null;
  createdAt: string | null;
  updatedAt: string | null;
  runNumber: number | null;
};

function githubToken() {
  return process.env.GITHUB_DISPATCH_TOKEN?.trim() ?? "";
}

function emptyRun(status: CatalogRunStatus, configured: boolean): CatalogRun {
  return {
    configured,
    status,
    htmlUrl: null,
    createdAt: null,
    updatedAt: null,
    runNumber: null,
  };
}

function mapRun(run: {
  status?: string;
  conclusion?: string | null;
  html_url?: string;
  created_at?: string;
  updated_at?: string;
  run_number?: number;
}): CatalogRun {
  let status: CatalogRunStatus = "queued";
  if (
    run.status === "queued" ||
    run.status === "pending" ||
    run.status === "waiting" ||
    run.status === "requested"
  ) {
    status = "queued";
  } else if (run.status === "in_progress") {
    status = "in_progress";
  } else if (run.status === "completed") {
    if (run.conclusion === "success") status = "success";
    else if (run.conclusion === "cancelled" || run.conclusion === "skipped") {
      status = "cancelled";
    } else status = "failure";
  }

  return {
    configured: true,
    status,
    htmlUrl: run.html_url ?? null,
    createdAt: run.created_at ?? null,
    updatedAt: run.updated_at ?? null,
    runNumber: run.run_number ?? null,
  };
}

function busy(status: CatalogRunStatus) {
  return status === "queued" || status === "in_progress";
}

async function github(path: string, init: RequestInit = {}) {
  const token = githubToken();
  const response = await fetch(path, {
    ...init,
    headers: {
      Accept: "application/vnd.github+json",
      Authorization: `Bearer ${token}`,
      "User-Agent": "SaveState",
      "X-GitHub-Api-Version": "2022-11-28",
      ...(init.body ? { "Content-Type": "application/json" } : {}),
      ...init.headers,
    },
  });
  return response;
}

async function latestRun(): Promise<CatalogRun> {
  if (!githubToken()) return emptyRun("unconfigured", false);

  const response = await github(`${workflow}/runs?per_page=1&branch=main`);
  if (!response.ok) {
    const text = await response.text();
    throw new Error(
      `GitHub workflow status failed (${response.status}): ${text.slice(0, 180)}`,
    );
  }

  const body = (await response.json()) as {
    workflow_runs?: Array<{
      status?: string;
      conclusion?: string | null;
      html_url?: string;
      created_at?: string;
      updated_at?: string;
      run_number?: number;
    }>;
  };
  const run = body.workflow_runs?.[0];
  if (!run) return emptyRun("none", true);
  return mapRun(run);
}

export const Route = createFileRoute("/api/trophies/catalog-run")({
  server: {
    handlers: {
      GET: async ({ request }) => {
        const { requireApiUser, apiErrorResponse, apiJson } = await import(
          "@/lib/api-auth.server"
        );

        try {
          await requireApiUser(request);
          return apiJson(await latestRun());
        } catch (err) {
          return apiErrorResponse(err);
        }
      },

      POST: async ({ request }) => {
        const { requireApiUser, apiErrorResponse, apiJson } = await import(
          "@/lib/api-auth.server"
        );

        try {
          await requireApiUser(request);
          if (!githubToken()) {
            return apiJson(
              {
                error:
                  "GITHUB_DISPATCH_TOKEN is not set on the server.",
              },
              503,
            );
          }

          const current = await latestRun();
          if (busy(current.status)) {
            return apiJson(
              { error: "A catalog sync is already running.", run: current },
              409,
            );
          }

          const response = await github(`${workflow}/dispatches`, {
            method: "POST",
            body: JSON.stringify({ ref: "main" }),
          });

          if (response.status !== 204 && !response.ok) {
            const text = await response.text();
            return apiJson(
              {
                error: `GitHub did not start the workflow (${response.status}): ${text.slice(0, 180)}`,
              },
              502,
            );
          }

          return apiJson({ ok: true, status: "queued" });
        } catch (err) {
          return apiErrorResponse(err);
        }
      },
    },
  },
});
