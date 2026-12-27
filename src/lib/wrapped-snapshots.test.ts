import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  isHighlightWindow,
  localCalendarDate,
  normalizeTimeZone,
  wrappedWindowState,
} from "./wrapped-snapshots.server.ts";

describe("wrapped date window rules (IST / user local time)", () => {
  it("normalizes invalid timezones back to Asia/Kolkata", () => {
    assert.equal(normalizeTimeZone("Asia/Kolkata"), "Asia/Kolkata");
    assert.equal(normalizeTimeZone("Not/A_Zone"), "Asia/Kolkata");
    assert.equal(normalizeTimeZone(null), "Asia/Kolkata");
  });

  it("blocks December previews and releases on 1 Jan of Y+1 in IST", () => {
    // 2026-12-31 18:00 UTC is 2026-12-31 23:30 IST -> still not ready
    const dec31Ist = localCalendarDate(new Date("2026-12-31T18:00:00Z"), "Asia/Kolkata");
    assert.equal(dec31Ist.isoDate, "2026-12-31");
    assert.equal(wrappedWindowState(2026, dec31Ist), "not_ready");
    assert.equal(isHighlightWindow(2026, dec31Ist), false);

    // 2026-12-31 19:00 UTC is 2027-01-01 00:30 IST -> released & highlighted!
    const jan1Ist = localCalendarDate(new Date("2026-12-31T19:00:00Z"), "Asia/Kolkata");
    assert.equal(jan1Ist.isoDate, "2027-01-01");
    assert.equal(wrappedWindowState(2026, jan1Ist), "provisional");
    assert.equal(isHighlightWindow(2026, jan1Ist), true);
  });

  it("keeps 1-15 Jan provisional/highlighted and locks on 16 Jan", () => {
    const jan15 = localCalendarDate(new Date("2027-01-15T12:00:00Z"), "Asia/Kolkata");
    assert.equal(wrappedWindowState(2026, jan15), "provisional");
    assert.equal(isHighlightWindow(2026, jan15), true);

    const jan16 = localCalendarDate(new Date("2027-01-16T00:00:00+05:30"), "Asia/Kolkata");
    assert.equal(wrappedWindowState(2026, jan16), "locked");
    assert.equal(isHighlightWindow(2026, jan16), false);

    // Older completed year (2025) stays locked and viewable.
    assert.equal(wrappedWindowState(2025, jan15), "locked");
    assert.equal(isHighlightWindow(2025, jan15), false);
  });
});
