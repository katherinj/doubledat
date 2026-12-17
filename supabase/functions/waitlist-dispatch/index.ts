// waitlist-dispatch: sends the waitlist's confirmation emails (docs/waitlist.md). Woken by the database (pg_net, after
// each signup and every minute while an email waits) with the x-dispatch-secret header. Settings:
// WAITLIST_DISPATCH_SECRET, WAITLIST_SITE_URL, WAITLIST_FROM and POSTMARK_SERVER_TOKEN, or WAITLIST_DRY_RUN.
import * as Sentry from "@sentry/deno";
import { createClient } from "@supabase/supabase-js";
import { readConfig } from "./config.ts";
import { type Deps, handle } from "./dispatch.ts";
import { DryRunMailer, PostmarkMailer } from "./mailer.ts";
import { scrubSentryEvent } from "./sentry.ts";

function required(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing ${name}`);
  return value;
}

const config = readConfig((name) => Deno.env.get(name));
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
  ...config,
  store: {
    async claim() {
      const { data, error } = await supabase.rpc("claim_waitlist_emails");
      if (error) throw new Error("claim failed");
      return Array.isArray(data) ? data : [];
    },
    async finish({ sent, refused }) {
      const { error } = await supabase.rpc("finish_waitlist_emails", { p_sent: sent, p_refused: refused });
      if (error) throw new Error("finish failed");
    },
  },
  mailer: config.postmark ? new PostmarkMailer(config.postmark) : new DryRunMailer(),
  log: (summary) => console.log(JSON.stringify({ fn: "waitlist-dispatch", ...summary })),
  report: (problem) => {
    console.error(JSON.stringify({ fn: "waitlist-dispatch", problem }));
    if (sentryDsn) Sentry.captureMessage(`waitlist-dispatch: ${problem}`, "error");
  },
};

Deno.serve(async (request) => {
  const response = await handle(request, deps);
  // The runtime may stop the worker once the response is sent: send any problem first.
  if (sentryDsn) await Sentry.flush(2000);
  return response;
});
