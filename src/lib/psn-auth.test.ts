import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  DAY_MS,
  NPSSO_LIFETIME_SECONDS,
  classifyPsnAuth,
  planPsnAuthWrite,
  sanitizePsnError,
  type PsnAuthRow,
  type PsnCredentialClock,
} from "./psn-auth.ts";

const now = new Date("2026-12-05T12:00:00.000Z");

function row(partial: Partial<PsnAuthRow> & Pick<PsnAuthRow, "status">): PsnAuthRow {
  return {
    expiresAt: null,
    lastOkAt: null,
    lastCheckedAt: now.toISOString(),
    lastError: null,
    ...partial,
  };
}

function clock(partial: Partial<PsnCredentialClock> = {}): PsnCredentialClock {
  return {
    credentialFingerprint: "abc123def456",
    mintedAt: "2026-10-08T12:00:00.000Z",
    expiresAt: "2026-12-06T12:00:00.000Z",
    ...partial,
  };
}

describe("classifyPsnAuth", () => {
  it("treats a missing row as unknown", () => {
    assert.deepEqual(classifyPsnAuth(null, now), {
      state: "unknown",
      expiresAt: null,
      daysLeft: null,
      lastOkAt: null,
      lastCheckedAt: null,
      lastError: null,
    });
  });

  it("keeps an ok row with no expiry as ok and hides the countdown", () => {
    const classified = classifyPsnAuth(row({ status: "ok" }), now);
    assert.equal(classified.state, "ok");
    assert.equal(classified.daysLeft, null);
    assert.equal(classified.expiresAt, null);
  });

  it("warns at exactly 4 days and stays ok one millisecond later", () => {
    const at4 = classifyPsnAuth(
      row({ status: "ok", expiresAt: new Date(now.getTime() + 4 * DAY_MS) }),
      now,
    );
    const after4 = classifyPsnAuth(
      row({
        status: "ok",
        expiresAt: new Date(now.getTime() + 4 * DAY_MS + 1),
      }),
      now,
    );
    assert.equal(at4.state, "warn4");
    assert.equal(at4.daysLeft, 4);
    assert.equal(after4.state, "ok");
  });

  it("warns at exactly 1 day and uses warn4 one millisecond later", () => {
    const at1 = classifyPsnAuth(
      row({ status: "ok", expiresAt: new Date(now.getTime() + DAY_MS) }),
      now,
    );
    const after1 = classifyPsnAuth(
      row({
        status: "ok",
        expiresAt: new Date(now.getTime() + DAY_MS + 1),
      }),
      now,
    );
    assert.equal(at1.state, "warn1");
    assert.equal(at1.daysLeft, 1);
    assert.equal(after1.state, "warn4");
  });

  it("expires at exactly 0 and one millisecond before that is still warn1", () => {
    const at0 = classifyPsnAuth(
      row({ status: "ok", expiresAt: now }),
      now,
    );
    const before = classifyPsnAuth(
      row({ status: "ok", expiresAt: new Date(now.getTime() + 1) }),
      now,
    );
    assert.equal(at0.state, "expired");
    assert.equal(at0.daysLeft, 0);
    assert.equal(before.state, "warn1");
  });

  it("treats a failed report as expired even when the countdown remains", () => {
    const classified = classifyPsnAuth(
      row({
        status: "failed",
        expiresAt: new Date(now.getTime() + 10 * DAY_MS),
        lastError: "Sony rejected the session",
      }),
      now,
    );
    assert.equal(classified.state, "expired");
    assert.equal(classified.lastError, "Sony rejected the session");
    assert.ok(classified.daysLeft != null && classified.daysLeft > 4);
  });
});

describe("planPsnAuthWrite", () => {
  it("creates the row and starts the clock on the first ok", () => {
    const plan = planPsnAuthWrite(
      null,
      { status: "ok", fingerprint: "abc123def456" },
      now,
    );
    assert.equal(plan.create, true);
    assert.equal(plan.resetClock, true);
    assert.equal(plan.credentialFingerprint, "abc123def456");
    assert.equal(plan.mintedAt, now.toISOString());
    assert.equal(
      plan.expiresAt,
      new Date(now.getTime() + NPSSO_LIFETIME_SECONDS * 1000 - DAY_MS).toISOString(),
    );
  });

  it("does not reset the clock when the fingerprint matches", () => {
    const existing = clock();
    const plan = planPsnAuthWrite(
      existing,
      { status: "ok", fingerprint: existing.credentialFingerprint! },
      now,
    );
    assert.equal(plan.create, false);
    assert.equal(plan.resetClock, false);
    assert.equal(plan.mintedAt, existing.mintedAt);
    assert.equal(plan.expiresAt, existing.expiresAt);
    assert.equal(plan.credentialFingerprint, existing.credentialFingerprint);
  });

  it("resets the clock when the fingerprint changes", () => {
    const existing = clock();
    const plan = planPsnAuthWrite(
      existing,
      { status: "ok", fingerprint: "fff000111222" },
      now,
    );
    assert.equal(plan.resetClock, true);
    assert.equal(plan.credentialFingerprint, "fff000111222");
    assert.equal(plan.mintedAt, now.toISOString());
    assert.notEqual(plan.expiresAt, existing.expiresAt);
  });

  it("never changes dates or the fingerprint on failure", () => {
    const existing = clock();
    const plan = planPsnAuthWrite(
      existing,
      { status: "failed", fingerprint: "fff000111222", error: "denied" },
      now,
    );
    assert.equal(plan.create, false);
    assert.equal(plan.resetClock, false);
    assert.equal(plan.status, "failed");
    assert.equal(plan.credentialFingerprint, existing.credentialFingerprint);
    assert.equal(plan.mintedAt, existing.mintedAt);
    assert.equal(plan.expiresAt, existing.expiresAt);
    assert.equal(plan.lastError, "denied");
  });

  it("creates a failed row without inventing a mint time", () => {
    const plan = planPsnAuthWrite(
      null,
      { status: "failed", fingerprint: "abc123def456", error: "denied" },
      now,
    );
    assert.equal(plan.create, true);
    assert.equal(plan.credentialFingerprint, null);
    assert.equal(plan.mintedAt, null);
    assert.equal(plan.expiresAt, null);
  });
});

describe("sanitizePsnError", () => {
  it("drops token-like strings and caps the length", () => {
    const raw = `session ${"a".repeat(40)} ${"b".repeat(400)}`;
    const cleaned = sanitizePsnError(raw);
    assert.ok(cleaned);
    assert.equal(cleaned.includes("a".repeat(20)), false);
    assert.ok(cleaned.includes("[redacted]"));
    assert.ok(cleaned.length <= 300);
  });
});
