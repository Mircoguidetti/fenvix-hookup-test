import test from "node:test";
import assert from "node:assert/strict";
test("passes", () => { assert.equal(1 + 1, 2); });
test("fails on purpose (block D probe: red must stay red)", () => { assert.equal(1 + 1, 3); });
