import { type Report, reportEmail, reportSchema } from "./email.ts";
import type { Mailer } from "./mailer.ts";

/** Reports waiting for an alert, through the service-role RPCs claim_report_alerts and finish_report_alerts. */
export interface ReportStore {
  claim(): Promise<unknown[]>;
  finish(ids: string[]): Promise<void>;
}

/** What report-alert reports to Sentry. Fixed strings, so nothing about a report can reach the error tracker. */
export type Problem = "claim_failed" | "finish_failed" | "invalid_rows" | "email_failed";

export type Deps = {
  secret: string;
  store: ReportStore;
  mailer: Mailer;
  appEnv: string;
  sqlEditorUrl?: string;
  /** Counts only: never ids or addresses. */
  log: (summary: Record<string, number>) => void;
  report?: (problem: Problem) => void;
};

/** Constant-time comparison, so the secret can't be guessed a byte at a time. */
export function sameSecret(given: string | null, expected: string): boolean {
  if (given === null || expected.length === 0) return false;
  const a = new TextEncoder().encode(given);
  const b = new TextEncoder().encode(expected);
  let diff = a.length ^ b.length;
  for (let i = 0; i < Math.max(a.length, b.length); i++) diff |= (a[i] ?? 0) ^ (b[i] ?? 0);
  return diff === 0;
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

/** Emails the safety team about every waiting report. Called by the database (pg_net) with the shared secret. */
export async function handle(request: Request, deps: Deps): Promise<Response> {
  // Nothing in the body is used, so it is never read.
  await request.body?.cancel();
  if (!sameSecret(request.headers.get("x-dispatch-secret"), deps.secret)) return json(401, { error: "unauthorized" });
  if (request.method !== "POST") return json(405, { error: "method not allowed" });

  let claimed: unknown[];
  try {
    claimed = await deps.store.claim();
  } catch {
    deps.report?.("claim_failed");
    return json(502, { error: "unavailable" });
  }

  const reports: Report[] = [];
  for (const raw of claimed) {
    const parsed = reportSchema.safeParse(raw);
    if (parsed.success) reports.push(parsed.data);
  }
  const invalid = claimed.length - reports.length;
  if (invalid > 0) deps.report?.("invalid_rows");

  if (reports.length > 0) {
    try {
      await deps.mailer.send(reportEmail(reports, deps));
    } catch {
      // The claimed reports come back after their backoff.
      deps.report?.("email_failed");
      return json(502, { error: "unavailable" });
    }
    try {
      await deps.store.finish(reports.map((r) => r.id));
    } catch {
      // They are emailed again later: a second alert beats a missed one.
      deps.report?.("finish_failed");
      return json(502, { error: "unavailable" });
    }
  }

  const summary = { claimed: claimed.length, alerted: reports.length, invalid };
  deps.log(summary);
  return json(200, summary);
}
