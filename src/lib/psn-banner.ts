export type PsnAuthState = "unknown" | "ok" | "warn4" | "warn1" | "expired";

export type PsnAuthView = {
  state: PsnAuthState;
  expiresAt: string | null;
  daysLeft: number | null;
  lastOkAt: string | null;
  lastCheckedAt: string | null;
  lastError: string | null;
};

const states = new Set<PsnAuthState>([
  "unknown",
  "ok",
  "warn4",
  "warn1",
  "expired",
]);

export function readPsnAuth(raw: unknown): PsnAuthView {
  if (!raw || typeof raw !== "object") {
    return {
      state: "unknown",
      expiresAt: null,
      daysLeft: null,
      lastOkAt: null,
      lastCheckedAt: null,
      lastError: null,
    };
  }
  const row = raw as Record<string, unknown>;
  const state = typeof row.state === "string" ? row.state : "unknown";
  const days = row.daysLeft;
  return {
    state: states.has(state as PsnAuthState) ? (state as PsnAuthState) : "unknown",
    expiresAt: text(row.expiresAt),
    daysLeft: typeof days === "number" && Number.isFinite(days) ? days : null,
    lastOkAt: text(row.lastOkAt),
    lastCheckedAt: text(row.lastCheckedAt),
    lastError: text(row.lastError),
  };
}

function text(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return trimmed ? trimmed : null;
}

export function psnBannerDismissKey(
  status: PsnAuthView,
  localNow: Date,
): string | null {
  const expires = status.expiresAt ?? "none";
  if (status.state === "warn4") return `psnWarn|${expires}|4d`;
  if (status.state === "warn1") return `psnWarn|${expires}|1d`;
  if (status.state === "expired") {
    const y = localNow.getFullYear().toString().padStart(4, "0");
    const m = (localNow.getMonth() + 1).toString().padStart(2, "0");
    const d = localNow.getDate().toString().padStart(2, "0");
    return `psnExpired|${expires}|${y}-${m}-${d}`;
  }
  return null;
}

export function psnBannerText(status: PsnAuthView): string | null {
  if (status.state === "warn4" || status.state === "warn1") {
    if (status.daysLeft == null) {
      return "PSN session expires soon. See README section 3 to renew.";
    }
    const n = Math.min(9999, Math.max(1, Math.ceil(status.daysLeft)));
    const unit = n === 1 ? "day" : "days";
    return `PSN session expires in ${n} ${unit}. See README section 3 to renew.`;
  }
  if (status.state === "expired") {
    return "PSN session expired. Trophy catalog updates are paused. See README section 3 to renew, then run catalog sync from Sync Health.";
  }
  return null;
}

export function psnBannerVisible(
  status: PsnAuthView | null,
  dismissed: boolean,
): boolean {
  if (!status || !psnBannerText(status)) return false;
  return !dismissed;
}

export function readDismissed(key: string | null): boolean {
  if (!key) return true;
  try {
    return globalThis.localStorage?.getItem(key) === "1";
  } catch {
    return false;
  }
}

export function writeDismissed(key: string): void {
  try {
    globalThis.localStorage?.setItem(key, "1");
  } catch {
    /* Storage can be blocked. The banner still hides for this view. */
  }
}
