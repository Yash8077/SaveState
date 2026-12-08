export type WebActivityGame = {
  titleId: string;
  titleName: string;
  seconds: number;
  sessions: number;
  lastPlayed: string;
  platform: "ps4" | "ps5";
  libraryGameId: number | null;
  catalogId: string | null;
  linkedTitle: string | null;
  coverUrl: string | null;
  headerUrl: string | null;
};

export type WebActivity = {
  totals: { seconds: number; sessions: number; games: number; days: number };
  recent: Array<{
    titleId: string;
    titleName: string | null;
    createdDate: string;
    seconds: number;
    platform: "ps4" | "ps5";
    libraryGameId: number | null;
    catalogId: string | null;
    linkedTitle: string | null;
    coverUrl: string | null;
    headerUrl: string | null;
  }>;
  games: WebActivityGame[];
  daily: Array<{
    date: string;
    titleId: string;
    titleName: string;
    seconds: number;
    sessions: number;
    platform: "ps4" | "ps5";
    catalogId: string | null;
    linkedTitle: string | null;
    coverUrl: string | null;
    headerUrl: string | null;
  }>;
};

export async function linkActivityGame(input: {
  platform: "ps4" | "ps5";
  titleId: string;
  titleName?: string | null;
  previousCatalogId?: string | null;
  catalogId: string;
  title: string;
  coverUrl: string | null;
  headerUrl: string | null;
}) {
  const response = await fetch("/api/activity/link", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Accept: "application/json",
    },
    body: JSON.stringify(input),
  });

  if (!response.ok) {
    const body = (await response.json().catch(() => null)) as {
      error?: string;
    } | null;
    throw new Error(body?.error || `Link request failed: HTTP ${response.status}`);
  }

  return (await response.json()) as {
    ok: true;
    platform: "ps4" | "ps5";
    titleId: string;
    catalogId: string;
    title: string;
    coverUrl: string | null;
    headerUrl: string | null;
  };
}

export async function getActivity(
  signal?: AbortSignal,
  month?: string,
): Promise<WebActivity> {
  const params = new URLSearchParams({ limit: "200" });
  if (month) params.set("month", month);

  const response = await fetch(`/api/activity?${params.toString()}`, {
    signal,
    headers: { Accept: "application/json" },
  });

  if (!response.ok) {
    throw new Error(`Activity request failed: HTTP ${response.status}`);
  }

  return (await response.json()) as WebActivity;
}
