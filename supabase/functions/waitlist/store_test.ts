import { assertEquals, assertRejects } from "@std/assert";
import { type Rpc, waitlistStore } from "./store.ts";
import { InvalidSignupError } from "./waitlist.ts";

const signup = {
  email: "waitlist+test@example.com",
  state_code: "NY" as const,
  city_code: "brooklyn",
  custom_state: null,
  custom_city: null,
  platform: null,
  referral_source: "friend",
  adult_confirmed: true as const,
  email_consent: true as const,
  consent_version: "2026-12-17",
};

function setUp(result: { data?: unknown; error?: { code?: string; message?: string } }) {
  const calls: [string, Record<string, unknown>][] = [];
  const rpc: Rpc = (name, args) => {
    calls.push([name, args]);
    return Promise.resolve({ data: result.data ?? null, error: result.error ?? null });
  };
  return { calls, store: waitlistStore(rpc, { try: 100, signup: 20 }) };
}

Deno.test("each step uses its own limit", async () => {
  const t = setUp({ data: true });
  assertEquals(await t.store.takeSlot("203.0.113.7", "try"), true);
  await t.store.takeSlot(null, "signup");
  assertEquals(t.calls, [
    ["take_waitlist_slot", { p_address: "203.0.113.7", p_step: "try", p_max: 100 }],
    ["take_waitlist_slot", { p_address: null, p_step: "signup", p_max: 20 }],
  ]);
});

Deno.test("an unclear answer about the limit is an error, not a pass", async () => {
  await assertRejects(() => setUp({ error: { code: "55000" } }).store.takeSlot(null, "try"));
  await assertRejects(() => setUp({}).store.takeSlot(null, "try"));
});

Deno.test("a signup is passed on whole, and only a refused answer is the visitor's fault", async () => {
  const t = setUp({});
  await t.store.join(signup);
  assertEquals(t.calls[0]?.[0], "join_waitlist");
  assertEquals(
    t.calls[0]?.[1],
    Object.fromEntries(Object.entries(signup).map(([name, value]) => [`p_${name}`, value])),
  );

  await assertRejects(() => setUp({ error: { code: "22023" } }).store.join(signup), InvalidSignupError, "");
  const down = setUp({ error: { code: "23514", message: "row contains waitlist+test@example.com" } });
  await assertRejects(() => down.store.join(signup), Error, "join failed");
});

Deno.test("a link reaches the database only as a hash", async () => {
  const t = setUp({ data: true });
  assertEquals(await t.store.useLink("confirm", "abc"), true);
  await t.store.useLink("leave", "abc");
  // SHA-256 of "abc", from the standard.
  const p_token_hash = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"; // gitleaks:allow
  assertEquals(t.calls, [["confirm_waitlist", { p_token_hash }], ["leave_waitlist", { p_token_hash }]]);

  assertEquals(await setUp({ data: false }).store.useLink("leave", "abc"), false);
  await assertRejects(() => setUp({ error: { code: "57014" } }).store.useLink("leave", "abc"), Error, "link failed");
  await assertRejects(() => setUp({}).store.useLink("leave", "abc"));
});
