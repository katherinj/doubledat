import { readJson } from "./body.ts";
import { requestSchema, type Signup } from "./signup.ts";

export type Step = "try" | "signup";
export type LinkAction = "confirm" | "leave";

/** The list, through service-role RPCs. */
export interface WaitlistStore {
  /** Counts a request against its network's hourly limit. False when it is over. */
  takeSlot(address: string | null, step: Step): Promise<boolean>;
  /** Saves a signup, or quietly changes nothing. Throws InvalidSignupError when the database refuses an answer. */
  join(signup: Signup): Promise<void>;
  /** Uses a link from an email. False when it is unknown, expired or replaced. */
  useLink(action: LinkAction, token: string): Promise<boolean>;
}

export class InvalidSignupError extends Error {}

/** What goes to Sentry. Fixed strings, so an address can't reach the error tracker. */
export type Problem = "store_failed" | "turnstile_failed";

export type Deps = {
  /** Allowed website origins. */
  origins: string[];
  store: WaitlistStore;
  passesTurnstile: (token: string) => Promise<boolean>;
  wait: (milliseconds: number) => Promise<void>;
  /** Fixed outcomes only: never addresses or answers. */
  log: (outcome: string) => void;
  report: (problem: Problem) => Promise<void>;
};

const maxBodyBytes = 8192;

/** Longer than saving takes, so how long the answer takes doesn't show whether an address was already on the list. */
export const joinMilliseconds = 400;

/**
 * Called by doubledat.co, whose visitors have no account. Anyone can call it, so a signup needs a fresh Turnstile
 * token, confirming or leaving needs the random token from an email, and all are limited per network. CORS only stops
 * other websites, not scripts.
 *
 * The website sends a link's token only when the person presses a button: mail scanners open links by themselves.
 */
export async function handle(request: Request, deps: Deps): Promise<Response> {
  const origin = request.headers.get("origin");
  if (origin === null || !deps.origins.includes(origin)) {
    await request.body?.cancel();
    return new Response(null, { status: 403, headers: { "Vary": "Origin" } });
  }
  const cors = { "Access-Control-Allow-Origin": origin, "Vary": "Origin" };
  const answer = (status: number, error?: string) =>
    Response.json(error ? { error } : { ok: true }, { status, headers: { ...cors, "Cache-Control": "no-store" } });

  if (request.method === "OPTIONS") {
    return new Response(null, {
      status: 204,
      headers: { ...cors, "Access-Control-Allow-Methods": "POST", "Access-Control-Allow-Headers": "content-type" },
    });
  }
  if (request.method !== "POST") {
    await request.body?.cancel();
    return answer(405, "method not allowed");
  }
  if (!/^application\/json\s*(;|$)/i.test(request.headers.get("content-type") ?? "")) {
    await request.body?.cancel();
    return answer(415, "send json");
  }

  const body = requestSchema.safeParse(await readJson(request, maxBodyBytes)).data;
  if (!body) return answer(400, "invalid request");

  // Cloudflare, in front of Supabase, sets this header itself. x-forwarded-for can be made up by the caller.
  const address = request.headers.get("cf-connecting-ip");
  const overLimit = () => {
    deps.log("over_limit");
    return answer(429, "try again later");
  };

  try {
    if (!(await deps.store.takeSlot(address, "try"))) return overLimit();

    if (body.action !== "join") {
      const worked = await deps.store.useLink(body.action, body.token);
      deps.log(worked ? body.action : "dead_link");
      return worked ? answer(200) : answer(410, "link no longer works");
    }

    let passed: boolean;
    try {
      passed = await deps.passesTurnstile(body.turnstile_token);
    } catch {
      await deps.report("turnstile_failed");
      return answer(502, "unavailable");
    }
    if (!passed) {
      deps.log("bot_check_failed");
      return answer(403, "check failed");
    }

    if (!(await deps.store.takeSlot(address, "signup"))) return overLimit();
    await Promise.all([deps.store.join(body.signup), deps.wait(joinMilliseconds)]);
  } catch (error) {
    if (error instanceof InvalidSignupError) {
      deps.log("refused");
      return answer(400, "invalid request");
    }
    await deps.report("store_failed");
    return answer(502, "unavailable");
  }
  // The same for everyone. It means "check your inbox", not "you're on the list".
  deps.log("accepted");
  return answer(202);
}
