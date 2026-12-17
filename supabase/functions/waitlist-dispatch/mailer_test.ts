import { assertEquals, assertRejects } from "@std/assert";
import type { Email } from "./email.ts";
import { DryRunMailer, PostmarkMailer } from "./mailer.ts";

const email = (id: string): Email => ({
  id,
  to: `${id}@example.com`,
  subject: "Hi",
  text: "text",
  html: "<p>html</p>",
});
const emails = [email("one"), email("two"), email("three")];

function mailer(answer: unknown, status = 200) {
  const calls: { url: string; token: string | null; body: unknown }[] = [];
  const postmark = new PostmarkMailer({ token: "token", from: "hello@doubledat.example" }, (url, init) => {
    calls.push({
      url: String(url),
      token: new Headers(init?.headers).get("x-postmark-server-token"),
      body: JSON.parse(String(init?.body)),
    });
    return Promise.resolve(Response.json(answer, { status }));
  });
  return { calls, postmark };
}

Deno.test("sends one batch, each email to one person, without tracking", async () => {
  const t = mailer([{ ErrorCode: 0 }]);
  assertEquals(await t.postmark.send([email("one")]), { sent: ["one"], refused: [] });
  assertEquals(t.calls, [{
    url: "https://api.postmarkapp.com/email/batch",
    token: "token",
    body: [{
      From: "hello@doubledat.example",
      To: "one@example.com",
      Subject: "Hi",
      TextBody: "text",
      HtmlBody: "<p>html</p>",
      MessageStream: "outbound",
      TrackOpens: false,
      TrackLinks: "None",
    }],
  }]);
});

Deno.test("tells sent, refused and retryable emails apart", async () => {
  const t = mailer([{ ErrorCode: 406 }, { ErrorCode: 0 }, { ErrorCode: 300 }]);
  assertEquals(await t.postmark.send(emails), { sent: ["two"], refused: ["one"] });
});

Deno.test("an outage or a strange answer fails the batch without quoting an address", async () => {
  const error = await assertRejects(() => mailer({ Message: "one@example.com" }, 500).postmark.send(emails), Error);
  assertEquals(error.message, "postmark refused the batch: 500");
  await assertRejects(() => mailer([{ ErrorCode: 0 }]).postmark.send(emails), Error, "another batch");
  await assertRejects(() => mailer({ ok: true }).postmark.send(emails));
});

Deno.test("a dry run sends nothing and says it did", async () => {
  assertEquals(await new DryRunMailer().send(emails), { sent: ["one", "two", "three"], refused: [] });
});
