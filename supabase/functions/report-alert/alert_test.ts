import { assert, assertEquals } from "@std/assert";
import { handle, type Problem, type ReportStore, sameSecret } from "./alert.ts";
import type { Email } from "./email.ts";
import type { Mailer } from "./mailer.ts";

const secret = "s3cret-for-tests";
const id1 = "00000000-0000-4000-8000-0000000000a1";
const id2 = "00000000-0000-4000-8000-0000000000a2";
const row = (id: string, reason: string) => ({ id, reason, created_at: "2026-12-15T12:00:00Z" });

class FakeStore implements ReportStore {
  claims = 0;
  finished: string[][] = [];
  failClaim = false;
  failFinish = false;
  constructor(private rows: unknown[]) {}
  claim() {
    this.claims++;
    return this.failClaim ? Promise.reject(new Error("down")) : Promise.resolve(this.rows);
  }
  finish(ids: string[]) {
    if (this.failFinish) return Promise.reject(new Error("down"));
    this.finished.push(ids);
    return Promise.resolve();
  }
}

class FakeMailer implements Mailer {
  emails: Email[] = [];
  fail = false;
  send(email: Email) {
    if (this.fail) return Promise.reject(new Error("down"));
    this.emails.push(email);
    return Promise.resolve();
  }
}

function setUp(rows: unknown[]) {
  const store = new FakeStore(rows);
  const mailer = new FakeMailer();
  const logs: Record<string, number>[] = [];
  const problems: Problem[] = [];
  const call = (init: { secret?: string; method?: string } = {}) => {
    const headers = new Headers();
    const given = "secret" in init ? init.secret : secret;
    if (given !== undefined) headers.set("x-dispatch-secret", given);
    const method = init.method ?? "POST";
    const request = new Request("http://localhost/report-alert", {
      method,
      headers,
      body: method === "GET" ? undefined : "{}",
    });
    return handle(request, {
      secret,
      store,
      mailer,
      appEnv: "staging",
      log: (s) => logs.push(s),
      report: (p) => problems.push(p),
    });
  };
  return { store, mailer, logs, problems, call };
}

Deno.test("a call without the secret is refused before anything is read", async () => {
  const t = setUp([row(id1, "other")]);
  for (const given of [undefined, "", "wrong", `${secret}x`]) {
    assertEquals((await t.call({ secret: given })).status, 401);
  }
  assertEquals(t.store.claims, 0);
  assertEquals(t.mailer.emails, []);
});

Deno.test("only POST is accepted", async () => {
  assertEquals((await setUp([]).call({ method: "GET" })).status, 405);
});

Deno.test("waiting reports go out in one email and are marked done", async () => {
  const t = setUp([row(id1, "underage"), row(id2, "other")]);
  assertEquals((await t.call()).status, 200);
  assertEquals(t.mailer.emails.length, 1);
  assertEquals(t.store.finished, [[id1, id2]]);
  assertEquals(t.logs, [{ claimed: 2, alerted: 2, invalid: 0 }]);
  assertEquals(t.problems, []);
});

Deno.test("with nothing waiting, no email is sent", async () => {
  const t = setUp([]);
  assertEquals((await t.call()).status, 200);
  assertEquals(t.mailer.emails, []);
  assertEquals(t.store.finished, []);
});

Deno.test("a failed email leaves the reports for a retry and is reported", async () => {
  const t = setUp([row(id1, "safety")]);
  t.mailer.fail = true;
  assertEquals((await t.call()).status, 502);
  assertEquals(t.store.finished, []);
  assertEquals(t.problems, ["email_failed"]);
});

Deno.test("database failures are reported as fixed codes", async () => {
  const claim = setUp([]);
  claim.store.failClaim = true;
  assertEquals((await claim.call()).status, 502);
  assertEquals(claim.problems, ["claim_failed"]);

  const finish = setUp([row(id1, "other")]);
  finish.store.failFinish = true;
  assertEquals((await finish.call()).status, 502);
  assertEquals(finish.problems, ["finish_failed"]);
});

Deno.test("a malformed row doesn't hold back the others", async () => {
  const t = setUp([{ id: "nope" }, row(id1, "other")]);
  assertEquals((await t.call()).status, 200);
  assertEquals(t.store.finished, [[id1]]);
  assertEquals(t.problems, ["invalid_rows"]);
});

Deno.test("secrets are compared exactly", () => {
  assert(sameSecret("abc", "abc"));
  assert(!sameSecret("abd", "abc"));
  assert(!sameSecret("ab", "abc"));
  assert(!sameSecret(null, "abc"));
  assert(!sameSecret("", ""), "an empty configured secret never matches");
});
