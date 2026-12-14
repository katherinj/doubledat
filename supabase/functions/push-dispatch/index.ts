// push-dispatch: sends due notifications from public.notifications as FCM pushes (DD-TDD-001 sections 7 and 8).
// Woken by the database (pg_net, every minute and after new notifications) with the x-dispatch-secret header.
import * as Sentry from "@sentry/deno";
import { createClient } from "@supabase/supabase-js";
import { DryRunFcmClient, type FcmClient, HttpFcmClient, serviceAccountSchema } from "./fcm.ts";
import { handle, type Problem, type PushStore } from "./dispatch.ts";
import { scrubSentryEvent } from "./sentry.ts";

function required(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing ${name}`);
  return value;
}

const supabase = createClient(required("SUPABASE_URL"), required("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});

const store: PushStore = {
  async claim(limit) {
    const { data, error } = await supabase.rpc("claim_push_batch", { p_limit: limit });
    if (error) throw new Error("claim failed");
    return Array.isArray(data) ? data : [];
  },
  async finish(sent, deadTokens) {
    const { error } = await supabase.rpc("finish_push", { p_sent: sent, p_dead_tokens: deadTokens });
    if (error) throw new Error("finish failed");
  },
};

function fcmClient(): FcmClient {
  const account = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (account) return new HttpFcmClient(serviceAccountSchema.parse(JSON.parse(account)));
  if (Deno.env.get("PUSH_DRY_RUN") === "true") return new DryRunFcmClient();
  throw new Error("missing FIREBASE_SERVICE_ACCOUNT (or PUSH_DRY_RUN=true for a local stack)");
}

// Sentry is on only when the SENTRY_DSN secret is set. No default integrations (the edge runtime has no globals
// to hook), no tracing, no personal data; events carry a fixed problem code and pass through scrubSentryEvent.
const sentryDsn = Deno.env.get("SENTRY_DSN");
if (sentryDsn) {
  Sentry.init({
    dsn: sentryDsn,
    environment: Deno.env.get("APP_ENV") ?? "local",
    defaultIntegrations: false,
    // Sentry v11 replaced sendDefaultPii with per-category settings: collect none of them.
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

const deps = {
  secret: required("PUSH_DISPATCH_SECRET"),
  store,
  fcm: fcmClient(),
  log: (summary: Record<string, number>) => console.log(JSON.stringify({ fn: "push-dispatch", ...summary })),
  report: (problem: Problem) => {
    if (sentryDsn) Sentry.captureMessage(`push-dispatch: ${problem}`, "error");
  },
};

Deno.serve(async (request) => {
  const response = await handle(request, deps);
  // The runtime may stop the worker once the response is sent: send any report first.
  if (sentryDsn) await Sentry.flush(2000);
  return response;
});
