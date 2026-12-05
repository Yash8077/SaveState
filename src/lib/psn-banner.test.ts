import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  psnBannerDismissKey,
  psnBannerText,
  psnBannerVisible,
  readPsnAuth,
  type PsnAuthView,
} from "./psn-banner.ts";

const local = new Date(2026, 11, 5, 21, 0);
const expires = "2026-12-09T12:00:00.000Z";

function view(partial: Partial<PsnAuthView> & Pick<PsnAuthView, "state">): PsnAuthView {
  return {
    expiresAt: null,
    daysLeft: null,
    lastOkAt: null,
    lastCheckedAt: null,
    lastError: null,
    ...partial,
  };
}

describe("psn banner", () => {
  it("treats a missing payload as unknown", () => {
    assert.equal(readPsnAuth(null).state, "unknown");
    assert.equal(psnBannerVisible(readPsnAuth(undefined), false), false);
  });

  it("keeps warn4 and warn1 dismissals separate", () => {
    const warn4 = view({ state: "warn4", expiresAt: expires, daysLeft: 4 });
    const warn1 = view({ state: "warn1", expiresAt: expires, daysLeft: 1 });
    assert.equal(psnBannerDismissKey(warn4, local), `psnWarn|${expires}|4d`);
    assert.equal(psnBannerDismissKey(warn1, local), `psnWarn|${expires}|1d`);
    assert.notEqual(
      psnBannerDismissKey(warn4, local),
      psnBannerDismissKey(warn1, local),
    );
  });

  it("dismisses expired once per local day and uses none without an expiry", () => {
    const expired = view({ state: "expired", expiresAt: expires });
    assert.equal(
      psnBannerDismissKey(expired, local),
      `psnExpired|${expires}|2026-12-05`,
    );
    assert.equal(
      psnBannerDismissKey(expired, new Date(2026, 11, 6)),
      `psnExpired|${expires}|2026-12-06`,
    );
    assert.equal(
      psnBannerDismissKey(view({ state: "expired" }), local),
      "psnExpired|none|2026-12-05",
    );
  });

  it("hides ok and a dismissed warning", () => {
    const ok = view({ state: "ok" });
    const warn = view({ state: "warn4", daysLeft: 4, expiresAt: expires });
    assert.equal(psnBannerDismissKey(ok, local), null);
    assert.equal(psnBannerVisible(ok, false), false);
    assert.equal(psnBannerVisible(warn, false), true);
    assert.equal(psnBannerVisible(warn, true), false);
  });

  it("uses the same banner sentences as the Android app", () => {
    assert.equal(
      psnBannerText(view({ state: "warn4", daysLeft: 4 })),
      "PSN session expires in 4 days. See README section 3 to renew.",
    );
    assert.equal(
      psnBannerText(view({ state: "warn1", daysLeft: 0.2 })),
      "PSN session expires in 1 day. See README section 3 to renew.",
    );
    assert.match(
      psnBannerText(view({ state: "expired" })) ?? "",
      /Trophy catalog updates are paused/,
    );
  });
});
