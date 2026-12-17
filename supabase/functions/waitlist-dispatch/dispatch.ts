import { type Claim, claimSchema, confirmationEmail } from "./email.ts";
import type { Mailer, Outcome } from "./mailer.ts";

/** Waiting emails, through the service-role RPCs claim_waitlist_emails and finish_waitlist_emails. */
export interface EmailStore {
  claim(): Promise<unknown[]>;
  finish(outcome: Outcome): Promise<void>;
}

/** What goes to Sentry. Fixed strings, so an address or link can't reach the error tracker. */
export type Problem = "claim_failed" | "finish_failed" | "invalid_rows" | "send_failed" | "some_not_sent";

export type Deps = {
  secret: string;
  store: EmailStore;
  mailer: Mailer;
  siteUrl: string;
  appEnv: string;
  /** Counts only: never ids, addresses or links. */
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

/** Sends the waiting confirmation emails. Called by the database (pg_net) with the shared secret. */
export async function handle(request: Request, deps: Deps): Promise<Response> {
  // Nothing in the body is used, so it is never read.
  await request.body?.cancel();
  if (!sameSecret(request.headers.get("x-dispatch-secret"), deps.secret)) {
    return Response.json({ error: "unauthorized" }, { status: 401 });
  }
  if (request.method !== "POST") return Response.json({ error: "method not allowed" }, { status: 405 });
  const unavailable = (problem: Problem) => {
    deps.report?.(problem);
    return Response.json({ error: "unavailable" }, { status: 502 });
  };

  let claimed: unknown[];
  try {
    claimed = await deps.store.claim();
  } catch {
    return unavailable("claim_failed");
  }
  const claims: Claim[] = claimed.flatMap((raw) => claimSchema.safeParse(raw).data ?? []);
  if (claims.length < claimed.length) deps.report?.("invalid_rows");

  let outcome: Outcome = { sent: [], refused: [] };
  if (claims.length > 0) {
    try {
      outcome = await deps.mailer.send(claims.map((claim) => confirmationEmail(claim, deps)));
    } catch {
      // The claimed emails come back after their wait.
      return unavailable("send_failed");
    }
    try {
      await deps.store.finish(outcome);
    } catch {
      // They are sent again later, with new links: a second email beats a missing one.
      return unavailable("finish_failed");
    }
  }

  const summary = { claimed: claimed.length, sent: outcome.sent.length, refused: outcome.refused.length };
  if (summary.sent + summary.refused < claims.length) deps.report?.("some_not_sent");
  deps.log(summary);
  return Response.json(summary);
}
