import { assert, assertEquals } from "@std/assert";
import type { Signup } from "./signup.ts";
import { handle, InvalidSignupError, joinMilliseconds, type Step, type WaitlistStore } from "./waitlist.ts";

const origin = "https://doubledat.example";
const signup = {
  email: "waitlist+test@example.com",
  state_code: "NY",
  city_code: "brooklyn",
  custom_state: null,
  custom_city: null,
  platform: null,
  referral_source: "friend",
  adult_confirmed: true,
  email_consent: true,
  consent_version: "2026-12-17",
};
const join = (changes: Record<string, unknown> = {}) => ({
  action: "join",
  turnstile_token: "bot-token",
  signup: { ...signup, ...changes },
});

type Options = {
  overLimit?: Step;
  joinError?: Error;
  slotError?: Error;
  turnstile?: () => Promise<boolean>;
  link?: () => Promise<boolean>;
};

function setUp(options: Options = {}) {
  const steps: string[] = [];
  const joined: Signup[] = [];
  const logs: string[] = [];
  const problems: string[] = [];
  const waits: number[] = [];
  const store: WaitlistStore = {
    takeSlot(address, step) {
      steps.push(`${step} ${address}`);
      return options.slotError ? Promise.reject(options.slotError) : Promise.resolve(options.overLimit !== step);
    },
    join(next) {
      steps.push("join");
      if (options.joinError) return Promise.reject(options.joinError);
      joined.push(next);
      return Promise.resolve();
    },
    useLink(action, token) {
      steps.push(`${action} ${token}`);
      return options.link?.() ?? Promise.resolve(true);
    },
  };
  const send = (body: BodyInit | null, init: { method?: string; headers?: Record<string, string> } = {}) =>
    handle(
      new Request("http://localhost/waitlist", {
        method: init.method ?? "POST",
        headers: { origin, "content-type": "application/json", "cf-connecting-ip": "203.0.113.7", ...init.headers },
        body,
      }),
      {
        origins: [origin],
        store,
        passesTurnstile: (token) => {
          steps.push(`turnstile ${token}`);
          return options.turnstile?.() ?? Promise.resolve(true);
        },
        wait: (milliseconds) => {
          waits.push(milliseconds);
          return Promise.resolve();
        },
        log: (outcome) => logs.push(outcome),
        report: (problem) => {
          problems.push(problem);
          return Promise.resolve();
        },
      },
    );
  return { steps, joined, logs, problems, waits, send, post: (body: unknown) => send(JSON.stringify(body)) };
}

Deno.test("a signup is limited, checked, limited again, then saved", async () => {
  const t = setUp();
  const response = await t.post(join({ email: "  waitlist+test@example.com " }));
  assertEquals(response.status, 202);
  assertEquals(await response.json(), { ok: true });
  assertEquals(response.headers.get("access-control-allow-origin"), origin);
  assertEquals(response.headers.get("cache-control"), "no-store");
  assertEquals(t.steps, ["try 203.0.113.7", "turnstile bot-token", "signup 203.0.113.7", "join"]);
  assertEquals(t.joined, [signup as Signup]);
  assertEquals(t.waits, [joinMilliseconds]);
});

Deno.test("logs say what happened, never who", async () => {
  for (const options of [{}, { joinError: new Error("waitlist+test@example.com") }, { overLimit: "try" as const }]) {
    const t = setUp(options);
    const response = await t.post(join());
    const written = JSON.stringify([t.logs, t.problems, await response.text()]);
    for (const secret of ["example.com", "brooklyn", "bot-token", "203.0.113"]) assert(!written.includes(secret));
  }
});

Deno.test("over the limit, nothing further runs", async () => {
  const tries = setUp({ overLimit: "try" });
  assertEquals((await tries.post(join())).status, 429);
  assertEquals(tries.steps, ["try 203.0.113.7"]);

  const signups = setUp({ overLimit: "signup" });
  assertEquals((await signups.post(join())).status, 429);
  assertEquals(signups.joined, []);
});

Deno.test("a made-up x-forwarded-for doesn't change whose limit is used", async () => {
  const t = setUp();
  await t.send(JSON.stringify(join()), { headers: { "x-forwarded-for": "198.51.100.1" } });
  assertEquals(t.steps[0], "try 203.0.113.7");
});

Deno.test("a failed or unreachable bot check saves nothing", async () => {
  const failed = setUp({ turnstile: () => Promise.resolve(false) });
  assertEquals((await failed.post(join())).status, 403);
  assertEquals(failed.joined, []);

  const down = setUp({ turnstile: () => Promise.reject(new Error("down")) });
  assertEquals((await down.post(join())).status, 502);
  assertEquals(down.joined, []);
  assertEquals(down.problems, ["turnstile_failed"]);
});

Deno.test("a database outage can be retried and is reported; a refused answer is not", async () => {
  for (const options of [{ joinError: new Error("down") }, { slotError: new Error("down") }]) {
    const t = setUp(options);
    assertEquals((await t.post(join())).status, 502);
    assertEquals(t.problems, ["store_failed"]);
  }
  const refused = setUp({ joinError: new InvalidSignupError() });
  assertEquals((await refused.post(join())).status, 400);
  assertEquals(refused.problems, []);
});

Deno.test("bad signups are refused before anything runs", async () => {
  const bad: Record<string, unknown>[] = [
    { email: "nope" },
    { email: `${"a".repeat(250)}@b.co` },
    { email: null },
    { state_code: "CA" },
    { state_code: null },
    { city_code: "New York" },
    { city_code: undefined },
    { state_code: "OTHER", city_code: null },
    { state_code: "OTHER", city_code: null, custom_state: "   " },
    { state_code: "OTHER", city_code: null, custom_state: "a".repeat(81) },
    { state_code: "OTHER", city_code: "other", custom_state: "Ohio" },
    { custom_state: "Ohio" },
    { custom_city: "Ithaca" },
    { city_code: "other", custom_city: "Ith\naca" },
    { platform: "windows" },
    { referral_source: 3 },
    { adult_confirmed: false },
    { adult_confirmed: "true" },
    { email_consent: false },
    { consent_version: undefined },
    { status: "confirmed" },
    { confirmed_at: "2026-12-17" },
  ];
  for (const changes of bad) {
    const t = setUp();
    assertEquals((await t.post(join(changes))).status, 400, JSON.stringify(changes));
    assertEquals(t.steps, []);
  }
  for (
    const body of [null, [], "join", {}, { ...join(), turnstile_token: "" }, { ...join(), extra: 1 }, {
      ...join(),
      action: "list",
    }]
  ) {
    const t = setUp();
    assertEquals((await t.post(body)).status, 400, JSON.stringify(body));
    assertEquals(t.steps, []);
  }
});

Deno.test("confirm and leave links are limited, then used, without a bot check", async () => {
  const token = "ab".repeat(32);
  for (const action of ["confirm", "leave"]) {
    const t = setUp();
    const response = await t.post({ action, token });
    assertEquals(response.status, 200);
    assertEquals(await response.json(), { ok: true });
    assertEquals(t.steps, ["try 203.0.113.7", `${action} ${token}`]);
    assertEquals(t.logs, [action]);
  }
  const limited = setUp({ overLimit: "try" });
  assertEquals((await limited.post({ action: "leave", token })).status, 429);
  assertEquals(limited.steps, ["try 203.0.113.7"]);
});

Deno.test("a dead link, a malformed one and an outage are told apart", async () => {
  const token = "ab".repeat(32);
  const dead = setUp({ link: () => Promise.resolve(false) });
  assertEquals((await dead.post({ action: "confirm", token })).status, 410);
  assertEquals(dead.logs, ["dead_link"]);

  const down = setUp({ link: () => Promise.reject(new Error(token)) });
  const response = await down.post({ action: "leave", token });
  assertEquals(response.status, 502);
  assert(!JSON.stringify([down.logs, down.problems, await response.text()]).includes(token));

  for (
    const body of [{ action: "confirm" }, { action: "leave", token: "nope" }, {
      action: "leave",
      token: "AB".repeat(32),
    }, {
      action: "leave",
      token,
      email: "waitlist+test@example.com",
    }]
  ) {
    const t = setUp();
    assertEquals((await t.post(body)).status, 400);
    assertEquals(t.steps, []);
  }
});

Deno.test("places outside the list are accepted, with international names", async () => {
  const t = setUp();
  const away = { state_code: "OTHER", city_code: null, custom_state: " Québec ", custom_city: "L'Île-Perrot" };
  assertEquals((await t.post(join(away))).status, 202);
  assertEquals(t.joined[0]?.custom_state, "Québec");
  assertEquals((await t.post(join({ city_code: "other", custom_city: "Ithaca" }))).status, 202);
});

Deno.test("only JSON of a sensible size is read", async () => {
  const t = setUp();
  assertEquals((await t.send("{nope")).status, 400);
  assertEquals((await t.send(null)).status, 400);
  assertEquals((await t.send(JSON.stringify({ ...join(), padding: "x".repeat(9000) }))).status, 400);
  assertEquals((await t.send(JSON.stringify(join()), { headers: { "content-type": "text/plain" } })).status, 415);
  assertEquals((await t.send(null, { method: "GET" })).status, 405);
  assertEquals(t.steps, []);
});

Deno.test("only the website's origins may call", async () => {
  const t = setUp();
  for (const other of ["https://evil.example", "null", `${origin}.evil.example`]) {
    const response = await t.send(JSON.stringify(join()), { headers: { origin: other } });
    assertEquals(response.status, 403);
    assertEquals(response.headers.get("access-control-allow-origin"), null);
  }
  assertEquals(t.steps, []);

  const preflight = await t.send(null, { method: "OPTIONS" });
  assertEquals(preflight.status, 204);
  assertEquals(preflight.headers.get("access-control-allow-origin"), origin);
  assertEquals(preflight.headers.get("access-control-allow-headers"), "content-type");
});
