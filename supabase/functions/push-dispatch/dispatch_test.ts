import { assert, assertEquals } from "@std/assert";
import { handle, type PushStore, sameSecret } from "./dispatch.ts";
import type { FcmClient, PushMessage, SendResult } from "./fcm.ts";

const secret = "s3cret-for-tests";
const ids = {
  match: "00000000-0000-4000-8000-0000000000a1",
  message: "00000000-0000-4000-8000-0000000000a2",
  matchId: "00000000-0000-4000-8000-0000000000b1",
};

function row(id: string, kind: string, tokens: string[]) {
  return {
    id,
    kind,
    like_id: null,
    match_id: ids.matchId,
    data: { duo_name: null, names: ["Jess", "Priya"], count: 2 },
    tokens: tokens.map((token) => ({ token, platform: "ios" })),
  };
}

class FakeStore implements PushStore {
  claimedWith: number[] = [];
  finished: { sent: string[]; dead: string[] }[] = [];
  constructor(private rows: unknown[]) {}
  claim(limit: number) {
    this.claimedWith.push(limit);
    return Promise.resolve(this.rows);
  }
  finish(sent: string[], dead: string[]) {
    this.finished.push({ sent, dead });
    return Promise.resolve();
  }
}

class FakeFcm implements FcmClient {
  messages: PushMessage[] = [];
  constructor(private results: Record<string, SendResult | "throw"> = {}) {}
  send(message: PushMessage): Promise<SendResult> {
    this.messages.push(message);
    const result = this.results[message.device.token] ?? "sent";
    if (result === "throw") return Promise.reject(new Error("network"));
    return Promise.resolve(result);
  }
}

function request(init: { secret?: string; method?: string; body?: string } = {}): Request {
  const headers = new Headers({ "Content-Type": "application/json" });
  if (init.secret !== undefined) headers.set("x-dispatch-secret", init.secret);
  const method = init.method ?? "POST";
  return new Request("http://localhost/push-dispatch", {
    method,
    headers,
    body: method === "GET" ? undefined : (init.body ?? "{}"),
  });
}

function deps(store: FakeStore, fcm: FakeFcm, logs: Record<string, number>[] = []) {
  return { secret, store, fcm, log: (s: Record<string, number>) => logs.push(s) };
}

Deno.test("a call without the secret is refused before anything is read", async () => {
  const store = new FakeStore([row(ids.match, "match", ["t1"])]);
  for (const given of [undefined, "", "wrong", `${secret}x`]) {
    const response = await handle(request({ secret: given }), deps(store, new FakeFcm()));
    assertEquals(response.status, 401);
    await response.body?.cancel();
  }
  assertEquals(store.claimedWith, []);
});

Deno.test("only POST is accepted", async () => {
  const response = await handle(request({ secret, method: "GET" }), deps(new FakeStore([]), new FakeFcm()));
  assertEquals(response.status, 405);
  await response.body?.cancel();
});

Deno.test("an invalid body is refused", async () => {
  for (const body of ["not json", '{"limit": 0}', '{"limit": 9999}', '{"other": 1}']) {
    const response = await handle(request({ secret, body }), deps(new FakeStore([]), new FakeFcm()));
    assertEquals(response.status, 400, body);
    await response.body?.cancel();
  }
});

Deno.test("due notifications are sent to every device and reported sent", async () => {
  const store = new FakeStore([row(ids.match, "match", ["t1", "t2"]), row(ids.message, "message", ["t3"])]);
  const fcm = new FakeFcm();
  const logs: Record<string, number>[] = [];
  const response = await handle(request({ secret, body: '{"limit": 50}' }), deps(store, fcm, logs));

  assertEquals(response.status, 200);
  assertEquals(store.claimedWith, [50]);
  assertEquals(fcm.messages.map((m) => m.device.token), ["t1", "t2", "t3"]);
  assertEquals(store.finished, [{ sent: [ids.match, ids.message], dead: [] }]);
  assertEquals(fcm.messages[2].text.body, "2 new messages in your chat with Jess & Priya");
  assertEquals(fcm.messages[2].data, { kind: "message", notification_id: ids.message, match_id: ids.matchId });
  assertEquals(fcm.messages[2].thread, ids.matchId, "messages in one chat group together");
  assertEquals(logs, [{ claimed: 2, sent: 2, retries: 0, dead_tokens: 0, invalid: 0 }]);
  await response.body?.cancel();
});

Deno.test("dead tokens are reported, and a push with only dead devices is done", async () => {
  const store = new FakeStore([row(ids.match, "match", ["gone"])]);
  const response = await handle(request({ secret }), deps(store, new FakeFcm({ gone: "dead" })));
  assertEquals(store.finished, [{ sent: [ids.match], dead: ["gone"] }]);
  await response.body?.cancel();
});

Deno.test("a push that fails on every device is left for a retry", async () => {
  const store = new FakeStore([row(ids.match, "match", ["t1", "t2"])]);
  const response = await handle(request({ secret }), deps(store, new FakeFcm({ t1: "retry", t2: "throw" })));
  assertEquals(store.finished, [{ sent: [], dead: [] }]);
  assertEquals((await response.json()).retries, 1);
});

Deno.test("a push that reached one device is done even if another failed", async () => {
  const store = new FakeStore([row(ids.match, "match", ["ok", "flaky"])]);
  const response = await handle(request({ secret }), deps(store, new FakeFcm({ flaky: "retry" })));
  assertEquals(store.finished, [{ sent: [ids.match], dead: [] }]);
  await response.body?.cancel();
});

Deno.test("a malformed row is skipped and counted, never sent", async () => {
  const store = new FakeStore([{ id: "nope" }, row(ids.match, "match", ["t1"])]);
  const fcm = new FakeFcm();
  const response = await handle(request({ secret }), deps(store, fcm));
  assertEquals(fcm.messages.length, 1);
  assertEquals((await response.json()).invalid, 1);
});

Deno.test("the log holds counts only", async () => {
  const logs: Record<string, number>[] = [];
  const response = await handle(
    request({ secret }),
    deps(new FakeStore([row(ids.match, "match", ["t1"])]), new FakeFcm(), logs),
  );
  await response.body?.cancel();
  const logged = JSON.stringify(logs);
  assert(!logged.includes("Jess") && !logged.includes("t1") && !logged.includes(ids.match));
});

Deno.test("secrets are compared exactly", () => {
  assert(sameSecret("abc", "abc"));
  assert(!sameSecret("abd", "abc"));
  assert(!sameSecret("ab", "abc"));
  assert(!sameSecret(null, "abc"));
  assert(!sameSecret("", ""), "an empty configured secret never matches");
});

Deno.test("reports a fixed problem code when claiming fails, and nothing else", async () => {
  const problems: string[] = [];
  const store = new FakeStore([]);
  store.claim = () => Promise.reject(new Error("token t1 for user u1"));
  const response = await handle(request({ secret }), {
    ...deps(store, new FakeFcm()),
    report: (p) => problems.push(p),
  });
  assertEquals(response.status, 502);
  assertEquals(problems, ["claim_failed"]);
});

Deno.test("reports FCM errors and invalid rows but not ordinary retries", async () => {
  const problems: string[] = [];
  const store = new FakeStore([row(ids.message, "message", ["t1", "t2"]), { id: "not-a-row" }]);
  const response = await handle(request({ secret }), {
    ...deps(store, new FakeFcm({ t1: "retry", t2: "throw" })),
    report: (p) => problems.push(p),
  });
  assertEquals(response.status, 200);
  assertEquals(problems, ["invalid_rows", "fcm_error"]);
});

Deno.test("a clean batch reports nothing", async () => {
  const problems: string[] = [];
  const store = new FakeStore([row(ids.match, "match", ["t1"])]);
  await handle(request({ secret }), { ...deps(store, new FakeFcm()), report: (p) => problems.push(p) });
  assertEquals(problems, []);
});
