import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { syncWrappedFixtures } from "./sync-wrapped-fixture.mjs";

describe("sync-wrapped-fixture", () => {
  it("keeps Flutter wrapped fixture copies identical to shared/wrapped", () => {
    const results = syncWrappedFixtures({ checkOnly: true });
    assert.equal(results.length, 2);
    assert.ok(results.every((r) => r.status === "in-sync"));
  });
});
