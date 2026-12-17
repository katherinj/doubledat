import { assert, assertEquals } from "@std/assert";
import { type Event, handle } from "./webhook.ts";

const credentials = "postmark:a-long-pässword";
const basic = (text: string) => `Basic ${btoa(String.fromCharCode(...new TextEncoder().encode(text)))}`;
const address = "waitlist+test@example.com";
const bounce = { RecordType: "Bounce", Type: "HardBounce", TypeCode: 1, Email: address, Content: "returned email" };

type Init = { method?: string; authorization?: string | null; traceId?: string | null; recordError?: boolean };

async function send(body: string | null, init: Init = {}) {
  const events: Event[] = [];
  const written: string[] = [];
  const headers = new Headers({ "content-type": "application/json" });
  if (init.authorization !== null) headers.set("authorization", init.authorization ?? basic(credentials));
  if (init.traceId !== null) headers.set("x-pm-webhook-trace-id", init.traceId ?? "trace-1");
  const response = await handle(
    new Request("http://localhost/waitlist-postmark", { method: init.method ?? "POST", headers, body }),
    {
      credentials,
      record: (event) => {
        events.push(event);
        return init.recordError ? Promise.reject(new Error(address)) : Promise.resolve();
      },
      log: (outcome) => written.push(outcome),
      report: (problem) => written.push(problem),
    },
  );
  assert(!(written.join() + (await response.text())).includes("example.com"));
  return { status: response.status, events, written };
}
const post = (report: unknown, init?: Init) => send(JSON.stringify(report), init);

Deno.test("permanent bounces, complaints and opt-outs take an address off the list", async () => {
  const change = { RecordType: "SubscriptionChange", Recipient: address, SuppressSending: true };
  for (
    const [report, kind] of [
      [bounce, "hard_bounce"],
      [{ ...bounce, Type: "BadEmailAddress" }, "hard_bounce"],
      [{ RecordType: "SpamComplaint", Type: "SpamComplaint", Email: address }, "spam_complaint"],
      [{ ...change, SuppressionReason: "ManualSuppression" }, "unsubscribed"],
      [{ ...change, SuppressionReason: "HardBounce" }, "hard_bounce"],
      [{ ...change, SuppressionReason: "SpamComplaint" }, "spam_complaint"],
    ] as const
  ) {
    const t = await post(report);
    assertEquals(t.status, 200);
    assertEquals(t.events, [{ id: "trace-1", email: address, kind }]);
    assertEquals(t.written, [kind]);
  }
});

Deno.test("temporary bounces and re-activations change nothing", async () => {
  for (
    const report of [
      { ...bounce, Type: "SoftBounce" },
      { ...bounce, Type: "Transient" },
      { RecordType: "SubscriptionChange", Recipient: address, SuppressSending: false, SuppressionReason: null },
    ]
  ) {
    const t = await post(report);
    assertEquals([t.status, t.events.length, t.written[0]], [200, 0, "ignored"]);
  }
});

Deno.test("a wrong or missing password is refused before anything is read", async () => {
  for (
    const authorization of [
      null,
      "",
      "Basic",
      basic("postmark:wrong"),
      basic(`${credentials}x`),
      `Bearer ${credentials}`,
    ]
  ) {
    const t = await post(bounce, { authorization });
    assertEquals([t.status, t.events.length], [401, 0]);
  }
  assertEquals((await send(null, { method: "GET" })).status, 405);
});

Deno.test("a report it can't read is refused for good, and someone is told", async () => {
  for (
    const body of [
      null,
      "{nope",
      "[]",
      JSON.stringify({ RecordType: "Open" }),
      JSON.stringify({ ...bounce, Email: null }),
      JSON.stringify({ ...bounce, Content: "x".repeat(1_000_000) }),
    ]
  ) {
    const t = await send(body);
    assertEquals([t.status, t.events.length, t.written[0]], [400, 0, "invalid_report"]);
  }
});

Deno.test("a database outage gets a 502, so Postmark tries again", async () => {
  const t = await post(bounce, { recordError: true });
  assertEquals([t.status, t.written[0]], [502, "store_failed"]);
});

Deno.test("without a usable trace ID, a repeated report still has the same ID", async () => {
  const first = await post(bounce, { traceId: null });
  const again = await post(bounce, { traceId: "x".repeat(101) });
  const other = await post({ ...bounce, ID: 2 }, { traceId: null });
  assertEquals(first.events[0]?.id.length, 64);
  assertEquals(again.events[0]?.id, first.events[0]?.id);
  assert(other.events[0]?.id !== first.events[0]?.id);
});
