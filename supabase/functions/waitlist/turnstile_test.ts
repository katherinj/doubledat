import { assert, assertEquals, assertRejects } from "@std/assert";
import { isTestSecret, turnstileCheck } from "./turnstile.ts";

const testSecret = "1x0000000000000000000000000000000AA";
const good = { success: true, hostname: "doubledat.example", action: "waitlist" };

function check(answer: unknown, secret = "0xsecret", status = 200) {
  const bodies: unknown[] = [];
  const passes = turnstileCheck({ secret, hostnames: ["doubledat.example"] }, (_url, init) => {
    bodies.push(JSON.parse(String(init?.body)));
    return Promise.resolve(Response.json(answer, { status }));
  });
  return { bodies, result: () => passes("bot-token") };
}

Deno.test("passes a token made by our form on our site, sending only the secret and token", async () => {
  const t = check(good);
  assert(await t.result());
  assertEquals(t.bodies, [{ secret: "0xsecret", response: "bot-token" }]);
});

Deno.test("refuses a failed token, another site's and another form's", async () => {
  for (
    const answer of [
      { ...good, success: false },
      { ...good, hostname: "evil.example" },
      { ...good, action: "login" },
      { success: true },
    ]
  ) {
    assertEquals(await check(answer).result(), false, JSON.stringify(answer));
  }
});

Deno.test("an outage or a strange answer is an error, not a pass", async () => {
  await assertRejects(() => check(good, "0xsecret", 500).result());
  await assertRejects(() => check({ ok: true }).result());
});

Deno.test("Cloudflare's test keys skip the site check only for themselves", async () => {
  const answer = { success: true, hostname: "example.com" };
  assert(await check(answer, testSecret).result());
  assertEquals(await check({ success: false }, testSecret).result(), false);
  assert(isTestSecret("2x0000000000000000000000000000000AA"));
  assert(!isTestSecret("0x4AAAAAAAexampleexampleexampleexample"));
});
