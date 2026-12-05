export const NPSSO_LIFETIME_SECONDS = 5_183_986;
export const DAY_MS = 24 * 60 * 60 * 1000;

export type PsnAuthState = "unknown" | "ok" | "warn4" | "warn1" | "expired";

export type PsnAuthRow = {
  status: "ok" | "failed";
  expiresAt: Date | string | null;
  lastOkAt: Date | string | null;
  lastCheckedAt: Date | string | null;
  lastError: string | null;
};

export type ClassifiedPsnAuth = {
  state: PsnAuthState;
  expiresAt: string | null;
  daysLeft: number | null;
  lastOkAt: string | null;
  lastCheckedAt: string | null;
  lastError: string | null;
};

export type PsnCredentialClock = {
  credentialFingerprint: string | null;
  mintedAt: string | null;
  expiresAt: string | null;
};

export type PsnAuthReport = {
  status: "ok" | "failed";
  fingerprint: string;
  error?: string;
};

export type PsnAuthWritePlan = {
  create: boolean;
  status: "ok" | "failed";
  resetClock: boolean;
  credentialFingerprint: string | null;
  mintedAt: string | null;
  expiresAt: string | null;
  lastError: string | null;
};

const tokenLike = /[A-Za-z0-9_+/=-]{20,}/g;

function instant(value: Date | string | null | undefined): string | null {
  if (value == null || value === "") return null;
  const date = value instanceof Date ? value : new Date(value);
  if (Number.isNaN(date.getTime())) return null;
  return date.toISOString();
}

export function sanitizePsnError(error: string | undefined): string | null {
  if (!error) return null;
  const cleaned = error.replace(tokenLike, "[redacted]").replace(/\s+/g, " ").trim();
  if (!cleaned) return null;
  return cleaned.slice(0, 300);
}

export function classifyPsnAuth(
  row: PsnAuthRow | null,
  now: Date,
): ClassifiedPsnAuth {
  if (!row) {
    return {
      state: "unknown",
      expiresAt: null,
      daysLeft: null,
      lastOkAt: null,
      lastCheckedAt: null,
      lastError: null,
    };
  }

  const expiresAt = instant(row.expiresAt);
  const expiresMs = expiresAt ? new Date(expiresAt).getTime() : null;
  const daysLeft =
    expiresMs == null ? null : (expiresMs - now.getTime()) / DAY_MS;

  let state: PsnAuthState;
  if (row.status === "failed") {
    state = "expired";
  } else if (expiresMs == null) {
    state = "ok";
  } else if (daysLeft != null && daysLeft <= 0) {
    state = "expired";
  } else if (daysLeft != null && daysLeft <= 1) {
    state = "warn1";
  } else if (daysLeft != null && daysLeft <= 4) {
    state = "warn4";
  } else {
    state = "ok";
  }

  return {
    state,
    expiresAt,
    daysLeft,
    lastOkAt: instant(row.lastOkAt),
    lastCheckedAt: instant(row.lastCheckedAt),
    lastError: row.lastError,
  };
}

export function planPsnAuthWrite(
  existing: PsnCredentialClock | null,
  report: PsnAuthReport,
  now: Date,
): PsnAuthWritePlan {
  if (report.status === "failed") {
    return {
      create: existing == null,
      status: "failed",
      resetClock: false,
      credentialFingerprint: existing?.credentialFingerprint ?? null,
      mintedAt: existing?.mintedAt ?? null,
      expiresAt: existing?.expiresAt ?? null,
      lastError: sanitizePsnError(report.error),
    };
  }

  const same = existing?.credentialFingerprint === report.fingerprint;
  const resetClock = existing == null || !same;
  const mintedAt = resetClock ? now.toISOString() : existing.mintedAt;
  const expiresAt = resetClock
    ? new Date(
        now.getTime() + NPSSO_LIFETIME_SECONDS * 1000 - DAY_MS,
      ).toISOString()
    : existing.expiresAt;

  return {
    create: existing == null,
    status: "ok",
    resetClock,
    credentialFingerprint: resetClock
      ? report.fingerprint
      : existing.credentialFingerprint,
    mintedAt,
    expiresAt,
    lastError: null,
  };
}
