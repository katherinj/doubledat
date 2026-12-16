import { assert, assertEquals, assertRejects } from "@std/assert";
import { PostmarkMailer } from "./mailer.ts";

const options = { token: "server-token", from: "alerts@example.test", to: "safety@example.test" };
const email = { subject: "1 new report", text: "body" };

Deno.test("an email goes to Postmark with the token, and without tracking", async () => {
  const calls: { url: string; init?: RequestInit }[] = [];
  const mailer = new PostmarkMailer(options, (url, init) => {
    calls.push({ url: String(url), init });
    return Promise.resolve(Response.json({ ErrorCode: 0, Message: "OK" }));
  });
  await mailer.send(email);

  assertEquals(calls.length, 1);
  assertEquals(calls[0].url, "https://api.postmarkapp.com/email");
  assertEquals(new Headers(calls[0].init?.headers).get("x-postmark-server-token"), "server-token");
  assertEquals(JSON.parse(String(calls[0].init?.body)), {
    From: "alerts@example.test",
    To: "safety@example.test",
    Subject: "1 new report",
    TextBody: "body",
    MessageStream: "outbound",
    TrackOpens: false,
    TrackLinks: "None",
  });
});

Deno.test("a refusal is an error that doesn't repeat the address", async () => {
  const answers = [
    () => Response.json({ ErrorCode: 406, Message: "safety@example.test is inactive" }, { status: 422 }),
    () => Response.json({ ErrorCode: 300, Message: "bad safety@example.test" }),
  ];
  for (const answer of answers) {
    const mailer = new PostmarkMailer(options, () => Promise.resolve(answer()));
    const error = await assertRejects(() => mailer.send(email), Error);
    assert(!error.message.includes("@"));
  }
});
