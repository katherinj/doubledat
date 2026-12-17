// waitlist: signups, and confirm and leave links, from doubledat.co (docs/waitlist.md). Settings: TURNSTILE_SECRET_KEY, WAITLIST_ORIGINS
// (comma-separated), and optionally WAITLIST_TRIES_PER_HOUR and WAITLIST_SIGNUPS_PER_HOUR.
import * as Sentry from "@sentry/deno";
import { createClient } from "@supabase/supabase-js";
import { readConfig } from "./config.ts";
import { scrubSentryEvent } from "./sentry.ts";
import { waitlistStore } from "./store.ts";
import { turnstileCheck } from "./turnstile.ts";
import { type Deps, handle } from "./waitlist.ts";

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
  origins: config.origins,
  store: waitlistStore((name, args) => supabase.rpc(name, args), config.limits),
  passesTurnstile: turnstileCheck({ secret: config.turnstileSecret, hostnames: config.hostnames }),
  wait: (milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds)),
  log: (outcome) => console.log(JSON.stringify({ fn: "waitlist", outcome })),
  report: async (problem) => {
    console.error(JSON.stringify({ fn: "waitlist", problem }));
    if (!sentryDsn) return;
    Sentry.captureMessage(`waitlist: ${problem}`, "error");
    // The runtime may stop the worker once the response is sent.
    await Sentry.flush(2000);
  },
};

Deno.serve((request) => handle(request, deps));
