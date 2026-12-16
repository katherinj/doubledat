// report-alert: emails the safety team about new reports (DD-TDD-001 sections 8 and 9). Woken by the database
// (pg_net, after each report and every minute while one waits) with the x-dispatch-secret header.
import * as Sentry from "@sentry/deno";
import { createClient } from "@supabase/supabase-js";
import { handle, type Problem, type ReportStore } from "./alert.ts";
import { sqlEditorUrl } from "./email.ts";
import { DryRunMailer, type Mailer, PostmarkMailer } from "./mailer.ts";
import { scrubSentryEvent } from "./sentry.ts";

function required(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing ${name}`);
  return value;
}

const supabaseUrl = required("SUPABASE_URL");
const supabase = createClient(supabaseUrl, required("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});

const store: ReportStore = {
  async claim() {
    const { data, error } = await supabase.rpc("claim_report_alerts");
    if (error) throw new Error("claim failed");
    return Array.isArray(data) ? data : [];
  },
  async finish(ids) {
    const { error } = await supabase.rpc("finish_report_alerts", { p_ids: ids });
    if (error) throw new Error("finish failed");
  },
};

function mailer(): Mailer {
  if (Deno.env.get("REPORT_ALERT_DRY_RUN") === "true") return new DryRunMailer();
  return new PostmarkMailer({
    token: required("POSTMARK_SERVER_TOKEN"),
    from: required("REPORT_ALERT_FROM"),
    to: required("REPORT_ALERT_TO"),
  });
}

const appEnv = Deno.env.get("APP_ENV") ?? "local";

// Sentry is on only when the SENTRY_DSN secret is set, and sends fixed problem codes: see push-dispatch.
const sentryDsn = Deno.env.get("SENTRY_DSN");
if (sentryDsn) {
  Sentry.init({
    dsn: sentryDsn,
    environment: appEnv,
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

const deps = {
  secret: required("REPORT_ALERT_SECRET"),
  store,
  mailer: mailer(),
  appEnv,
  sqlEditorUrl: sqlEditorUrl(supabaseUrl),
  log: (summary: Record<string, number>) => console.log(JSON.stringify({ fn: "report-alert", ...summary })),
  report: (problem: Problem) => {
    if (sentryDsn) Sentry.captureMessage(`report-alert: ${problem}`, "error");
  },
};

Deno.serve(async (request) => {
  const response = await handle(request, deps);
  // The runtime may stop the worker once the response is sent: send any problem first.
  if (sentryDsn) await Sentry.flush(2000);
  return response;
});
