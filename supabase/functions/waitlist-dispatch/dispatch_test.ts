import { assert, assertEquals } from "@std/assert";
import { handle } from "./dispatch.ts";
import type { Email } from "./email.ts";
import type { Outcome } from "./mailer.ts";

const secret = "dispatch-secret";
const claim = (n: number) => ({
  id: `f1000000-0000-4000-8000-00000000000${n}`,
  email: `person${n}@example.com`,
  confirm_token: String(n).repeat(64),
  leave_token: "b".repeat(64),
});

type Options = {
  rows?: unknown[];
  claimError?: boolean;
  finishError?: boolean;
  send?: (emails: Email[]) => Promise<Outcome>;
};

async function run(options: Options = {}, init: { method?: string; secret?: string | null } = {}) {
  const sent: Email[] = [];
  const finished: Outcome[] = [];
  const written: unknown[] = [];
  let claims = 0;
  const given = init.secret === undefined ? secret : init.secret;
  const response = await handle(
    new Request("http://localhost/waitlist-dispatch", {
      method: init.method ?? "POST",
      headers: given === null ? {} : { "x-dispatch-secret": given },
    }),
    {
      secret,
      siteUrl: "https://doubledat.example",
      appEnv: "production",
      store: {
        claim: () => {
          claims++;
          return options.claimError
            ? Promise.reject(new Error("person1@example.com"))
            : Promise.resolve(options.rows ?? []);
        },
        finish: (outcome) => {
          finished.push(outcome);
          return options.finishError ? Promise.reject(new Error("down")) : Promise.resolve();
        },
      },
      mailer: {
        send: (emails) => {
          sent.push(...emails);
          return options.send?.(emails) ?? Promise.resolve({ sent: emails.map((email) => email.id), refused: [] });
        },
      },
      log: (summary) => written.push(summary),
      report: (problem) => written.push(problem),
    },
  );
  const text = await response.text();
  // Whatever happened, no address or link is written down or answered.
  assert(!/example\.com|1{64}|b{64}/.test(JSON.stringify(written) + text));
  return { status: response.status, claims, sent, finished, written };
}

Deno.test("sends every claimed email to its own address, then marks them", async () => {
  const t = await run({ rows: [claim(1), claim(2)] });
  assertEquals(t.status, 200);
  assertEquals(t.sent.map((email) => email.to), ["person1@example.com", "person2@example.com"]);
  assert(t.sent[1]?.text.includes("2".repeat(64)) && !t.sent[1]?.text.includes("1".repeat(64)));
  assertEquals(t.finished, [{ sent: [claim(1).id, claim(2).id], refused: [] }]);
  assertEquals(t.written, [{ claimed: 2, sent: 2, refused: 0 }]);
});

Deno.test("with nothing waiting, nothing is sent", async () => {
  const t = await run();
  assertEquals([t.status, t.sent.length, t.finished.length], [200, 0, 0]);
});

Deno.test("only the database may call it", async () => {
  for (const given of [null, "", "wrong", `${secret}x`]) {
    const t = await run({ rows: [claim(1)] }, { secret: given });
    assertEquals([t.status, t.claims], [401, 0]);
  }
  assertEquals((await run({}, { method: "GET" })).status, 405);
});

Deno.test("emails that weren't sent stay in the queue, and someone is told", async () => {
  const some = await run({
    rows: [claim(1), claim(2)],
    send: (emails) => Promise.resolve({ sent: [emails[0]!.id], refused: [] }),
  });
  assertEquals(some.finished, [{ sent: [claim(1).id], refused: [] }]);
  assertEquals(some.written[0], "some_not_sent");

  const down = await run({ rows: [claim(1)], send: () => Promise.reject(new Error("person1@example.com")) });
  assertEquals([down.status, down.finished.length], [502, 0]);
  assertEquals(down.written, ["send_failed"]);
});

Deno.test("a row it can't read doesn't stop the others", async () => {
  const t = await run({ rows: [{ ...claim(1), confirm_token: "nope" }, claim(2)] });
  assertEquals(t.sent.length, 1);
  assertEquals(t.written, ["invalid_rows", { claimed: 2, sent: 1, refused: 0 }]);
});

Deno.test("a database outage is reported", async () => {
  assertEquals((await run({ claimError: true })).written, ["claim_failed"]);
  assertEquals((await run({ rows: [claim(1)], finishError: true })).written, ["finish_failed"]);
});
