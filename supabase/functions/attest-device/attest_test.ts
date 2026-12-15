import { assertEquals } from "@std/assert";
import type { AppCheckVerifier, Platform } from "./appcheck.ts";
import { type AttestationStore, type Deps, handle, type Outcome, RateLimitedError } from "./attest.ts";

const userId = "00000000-0000-4000-8000-000000000001";

class FakeStore implements AttestationStore {
  recorded: { userId: string; platform: Platform; appId: string }[] = [];
  constructor(private failWith?: Error) {}
  record(userId: string, platform: Platform, appId: string) {
    if (this.failWith) return Promise.reject(this.failWith);
    this.recorded.push({ userId, platform, appId });
    return Promise.resolve();
  }
}

const passes: AppCheckVerifier = (token) =>
  token === "good-device"
    ? Promise.resolve({ appId: "1:1:ios:a", platform: "ios" })
    : Promise.reject(new Error("bad token"));

function setup(overrides: Partial<Deps> = {}) {
  const store = overrides.store ?? new FakeStore();
  const outcomes: Outcome[] = [];
  const deps: Deps = {
    userIdFor: (token) => Promise.resolve(token === "user-jwt" ? userId : null),
    verifyAppCheck: passes,
    store,
    log: (outcome) => outcomes.push(outcome),
    ...overrides,
  };
  return { deps, store, outcomes };
}

function request(headers: Record<string, string>, method = "POST"): Request {
  return new Request("http://localhost/attest-device", { method, headers });
}

const signedIn = { Authorization: "Bearer user-jwt" };

Deno.test("a signed-in caller on a genuine device is recorded", async () => {
  const { deps, store, outcomes } = setup();
  const response = await handle(request({ ...signedIn, "X-Firebase-AppCheck": "good-device" }), deps);
  assertEquals(response.status, 200);
  assertEquals((store as FakeStore).recorded, [{ userId, platform: "ios", appId: "1:1:ios:a" }]);
  assertEquals(outcomes, ["attested"]);
});

Deno.test("a caller who is not signed in is refused before the device is checked", async () => {
  let checked = false;
  const { deps } = setup({
    verifyAppCheck: () => {
      checked = true;
      return passes("good-device");
    },
  });
  assertEquals((await handle(request({ "X-Firebase-AppCheck": "good-device" }), deps)).status, 401);
  assertEquals(
    (await handle(request({ Authorization: "Bearer someone-else", "X-Firebase-AppCheck": "good-device" }), deps))
      .status,
    401,
  );
  assertEquals(checked, false);
});

Deno.test("a sign-in check that throws counts as not signed in", async () => {
  const { deps } = setup({ userIdFor: () => Promise.reject(new Error("auth down")) });
  assertEquals((await handle(request({ ...signedIn, "X-Firebase-AppCheck": "good-device" }), deps)).status, 401);
});

Deno.test("a missing or failing device token is refused and nothing is recorded", async () => {
  const { deps, store, outcomes } = setup();
  assertEquals((await handle(request(signedIn), deps)).status, 403);
  assertEquals((await handle(request({ ...signedIn, "X-Firebase-AppCheck": "emulator" }), deps)).status, 403);
  assertEquals((store as FakeStore).recorded, []);
  assertEquals(outcomes, ["rejected", "rejected"]);
});

Deno.test("without App Check set up the function answers 503", async () => {
  const { deps } = setup({ verifyAppCheck: null });
  assertEquals((await handle(request({ ...signedIn, "X-Firebase-AppCheck": "good-device" }), deps)).status, 503);
});

Deno.test("checking too often answers 429", async () => {
  const { deps, outcomes } = setup({ store: new FakeStore(new RateLimitedError()) });
  assertEquals((await handle(request({ ...signedIn, "X-Firebase-AppCheck": "good-device" }), deps)).status, 429);
  assertEquals(outcomes, ["rate_limited"]);
});

Deno.test("a database failure answers 500 with a generic message", async () => {
  const { deps } = setup({ store: new FakeStore(new Error("connection refused at 10.0.0.1")) });
  const response = await handle(request({ ...signedIn, "X-Firebase-AppCheck": "good-device" }), deps);
  assertEquals(response.status, 500);
  assertEquals(await response.json(), { error: "something went wrong" });
});

Deno.test("only POST is accepted", async () => {
  const { deps } = setup();
  assertEquals((await handle(request(signedIn, "GET"), deps)).status, 405);
});
