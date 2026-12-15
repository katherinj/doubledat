import type { AppCheckVerifier, Platform } from "./appcheck.ts";

/** Where passed checks go: the service-role RPC record_attestation. */
export interface AttestationStore {
  /** Throws RateLimitedError when the account has checked too often. */
  record(userId: string, platform: Platform, appId: string): Promise<void>;
}

export class RateLimitedError extends Error {}

export type Deps = {
  /** The signed-in user's ID for a Supabase access token, or null when it isn't valid. */
  userIdFor: (accessToken: string) => Promise<string | null>;
  /** Null when App Check isn't set up for this project. */
  verifyAppCheck: AppCheckVerifier | null;
  store: AttestationStore;
  /** What happened, as a fixed code. Never tokens, IDs or emails. */
  log: (outcome: Outcome) => void;
};

export type Outcome =
  | "attested"
  | "unauthorized"
  | "not_configured"
  | "rejected"
  | "rate_limited"
  | "store_failed";

export const appCheckHeader = "X-Firebase-AppCheck";

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

function bearer(request: Request): string | null {
  const value = request.headers.get("Authorization");
  const match = value?.match(/^Bearer ([A-Za-z0-9._-]{1,4096})$/);
  return match ? match[1] : null;
}

/**
 * Records that the signed-in caller is using a genuine copy of the app on a real device. Checks the caller's
 * sign-in first, then the App Check token from the X-Firebase-AppCheck header. Errors are generic.
 */
export async function handle(request: Request, deps: Deps): Promise<Response> {
  await request.body?.cancel();
  if (request.method !== "POST") return json(405, { error: "method not allowed" });

  const accessToken = bearer(request);
  const userId = accessToken ? await deps.userIdFor(accessToken).catch(() => null) : null;
  if (!userId) {
    deps.log("unauthorized");
    return json(401, { error: "unauthorized" });
  }

  if (!deps.verifyAppCheck) {
    deps.log("not_configured");
    return json(503, { error: "not available" });
  }

  const appCheckToken = request.headers.get(appCheckHeader);
  if (!appCheckToken || appCheckToken.length > 8192) {
    deps.log("rejected");
    return json(403, { error: "device not verified" });
  }

  let result;
  try {
    result = await deps.verifyAppCheck(appCheckToken);
  } catch {
    deps.log("rejected");
    return json(403, { error: "device not verified" });
  }

  try {
    await deps.store.record(userId, result.platform, result.appId);
  } catch (error) {
    if (error instanceof RateLimitedError) {
      deps.log("rate_limited");
      return json(429, { error: "too many requests" });
    }
    deps.log("store_failed");
    return json(500, { error: "something went wrong" });
  }

  deps.log("attested");
  return json(200, { attested: true });
}
