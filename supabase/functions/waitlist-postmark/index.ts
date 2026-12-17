// waitlist-postmark: Postmark reports bounces, spam complaints and opt-outs here (docs/waitlist.md). Settings:
// WAITLIST_POSTMARK_USER and WAITLIST_POSTMARK_PASSWORD, the same as in the webhook's URL at Postmark.
import * as Sentry from "@sentry/deno";
import { createClient } from "@supabase/supabase-js";
import { scrubSentryEvent } from "./sentry.ts";
import { type Deps, handle } from "./webhook.ts";

function required(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing ${name}`);
  return value;
}

const password = required("WAITLIST_POSTMARK_PASSWORD");
if (password.length < 32) throw new Error("WAITLIST_POSTMARK_PASSWORD is too short");
const supabase = createClient(required("SUPABASE_URL"), required("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});

// Sentry is on only when the SENTRY_DSN secret is set, and sends fixed problem codes: see push-dispatch.
const sentryDsn = Deno.env.get("SENTRY_DSN");
if (sentryDsn) {
  Sentry.init({
    dsn: sentryDsn,
    environment: Deno.env.get("APP_ENV") ?? "local",
    defaultIntegrations: false,
    dataCollection: {
      userInfo: false,
      cookies: false,
      httpHeaders: false,
      httpBodies: [],
      urlQueryParams: false,
      graphQL: { document: false, variables: false },
      genAI: { inputs: false, outputs: false },
    },
    tracesSampleRate: 0,
    beforeSend: scrubSentryEvent,
  });
}

const deps: Deps = {
  credentials: `${required("WAITLIST_POSTMARK_USER")}:${password}`,
  async record({ id, email, kind }) {
    const { error } = await supabase.rpc("record_waitlist_event", { p_event_id: id, p_email: email, p_kind: kind });
    if (error) throw new Error("record failed");
  },
  log: (outcome) => console.log(JSON.stringify({ fn: "waitlist-postmark", outcome })),
  report: (problem) => {
    console.error(JSON.stringify({ fn: "waitlist-postmark", problem }));
    if (sentryDsn) Sentry.captureMessage(`waitlist-postmark: ${problem}`, "error");
  },
};

Deno.serve(async (request) => {
  const response = await handle(request, deps);
  // The runtime may stop the worker once the response is sent: send any problem first.
  if (sentryDsn) await Sentry.flush(2000);
  return response;
});
