import { assertEquals } from "@std/assert";
import type { ErrorEvent } from "@sentry/deno";
import { scrubSentryEvent } from "./sentry.ts";

Deno.test("a Sentry event loses the user, request, server name, breadcrumbs and extras", () => {
  const event: ErrorEvent = {
    type: undefined,
    message: "push-dispatch: claim_failed",
    user: { id: "u1", email: "someone@example.com" },
    request: { url: "https://example.supabase.co/functions/v1/push-dispatch", headers: { "x-dispatch-secret": "s" } },
    server_name: "edge-worker-7",
    breadcrumbs: [{ message: "token t1" }],
    extra: { token: "t1" },
  };
  assertEquals(scrubSentryEvent(event), { type: undefined, message: "push-dispatch: claim_failed" });
});
