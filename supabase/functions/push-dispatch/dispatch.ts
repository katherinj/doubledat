import { type PushRow, pushRowSchema, requestSchema } from "./rows.ts";
import type { FcmClient } from "./fcm.ts";
import { pushText } from "./text.ts";

/** The outbox, through the service-role RPCs claim_push_batch and finish_push. */
export interface PushStore {
  claim(limit: number): Promise<unknown[]>;
  finish(sent: string[], deadTokens: string[]): Promise<void>;
}

export type Deps = {
  secret: string;
  store: PushStore;
  fcm: FcmClient;
  /** Counts only: never names, tokens or ids. */
  log: (summary: Record<string, number>) => void;
  /** Something went wrong that someone should look at (Sentry when configured). A fixed code, never data. */
  report?: (problem: Problem) => void;
};

/** What push-dispatch reports. Fixed strings, so no token, text or id can reach the error tracker. */
export type Problem = "claim_failed" | "finish_failed" | "invalid_rows" | "fcm_error";

const defaultLimit = 100;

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

/** Sends one batch of due notifications. Called by the database (pg_net) with the shared secret. */
export async function handle(request: Request, deps: Deps): Promise<Response> {
  if (!sameSecret(request.headers.get("x-dispatch-secret"), deps.secret)) {
    await request.body?.cancel();
    return json(401, { error: "unauthorized" });
  }
  if (request.method !== "POST") return json(405, { error: "method not allowed" });

  let limit = defaultLimit;
  try {
    const text = await request.text();
    const body = requestSchema.parse(text.trim() === "" ? {} : JSON.parse(text));
    limit = body.limit ?? defaultLimit;
  } catch {
    return json(400, { error: "invalid request" });
  }

  let claimed: unknown[];
  try {
    claimed = await deps.store.claim(limit);
  } catch {
    deps.report?.("claim_failed");
    return json(502, { error: "unavailable" });
  }

  const sent: string[] = [];
  const dead = new Set<string>();
  let invalid = 0;
  let retries = 0;
  let fcmErrors = 0;

  for (const raw of claimed) {
    const parsed = pushRowSchema.safeParse(raw);
    if (!parsed.success) {
      invalid++;
      continue;
    }
    const outcome = await sendRow(parsed.data, deps.fcm);
    fcmErrors += outcome.errors;
    outcome.dead.forEach((token) => dead.add(token));
    if (outcome.done) sent.push(parsed.data.id);
    else retries++;
  }

  if (invalid > 0) deps.report?.("invalid_rows");
  if (fcmErrors > 0) deps.report?.("fcm_error");

  try {
    await deps.store.finish(sent, [...dead]);
  } catch {
    // The claimed rows come back after their backoff and are sent again: a duplicate beats a lost push.
    deps.report?.("finish_failed");
    return json(502, { error: "unavailable" });
  }

  const summary = { claimed: claimed.length, sent: sent.length, retries, dead_tokens: dead.size, invalid };
  deps.log(summary);
  return json(200, summary);
}

/** Done when any device got it, or every device is gone; otherwise it is retried later. */
async function sendRow(row: PushRow, fcm: FcmClient): Promise<{ done: boolean; dead: string[]; errors: number }> {
  const text = pushText(row);
  const data: Record<string, string> = { kind: row.kind, notification_id: row.id };
  if (row.like_id) data.like_id = row.like_id;
  if (row.match_id) data.match_id = row.match_id;
  const thread = row.kind === "message" && row.match_id ? row.match_id : undefined;

  let delivered = false;
  let retry = false;
  const dead: string[] = [];
  let errors = 0;
  for (const device of row.tokens) {
    let result;
    try {
      result = await fcm.send({ device, text, data, thread });
    } catch {
      // A thrown error (not an FCM answer) is a bug or an outage: retried, and reported.
      errors++;
      result = "retry" as const;
    }
    if (result === "sent") delivered = true;
    else if (result === "dead") dead.push(device.token);
    else retry = true;
  }
  return { done: delivered || !retry, dead, errors };
}
