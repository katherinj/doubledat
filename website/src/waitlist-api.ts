// Talks to the `waitlist` Edge Function (docs/waitlist.md). Answers and link tokens go only in the request body.
import { getTurnstileToken } from "./turnstile";
import type { WaitlistSubmission } from "./waitlist-form";

/**
 * Sends one signup; resolves to whether it was received. `challenge` is where Turnstile may show its box; `onAsk` is
 * called if it does.
 */
export type SendWaitlist = (
  submission: WaitlistSubmission,
  challenge: HTMLElement,
  onAsk: () => void,
) => Promise<boolean>;

export type LinkAction = "confirm" | "leave";
/** "dead" means the link is unknown, expired or replaced by a newer one. */
export type LinkResult = "done" | "dead" | "failed";
export type FollowLink = (action: LinkAction, token: string) => Promise<LinkResult>;

type WaitlistEnv = { VITE_WAITLIST_URL?: string; VITE_TURNSTILE_SITE_KEY?: string };

/** Without both settings the form is closed, says so, and the privacy notice says so too. */
export function isWaitlistOpen(env: WaitlistEnv): boolean {
  return Boolean(env.VITE_WAITLIST_URL && env.VITE_TURNSTILE_SITE_KEY);
}

function post(url: string, body: unknown): Promise<Response> {
  return fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
    credentials: "omit",
    referrerPolicy: "no-referrer",
    signal: AbortSignal.timeout(20_000),
  });
}

export function waitlistSender(env: WaitlistEnv): SendWaitlist | undefined {
  const { VITE_WAITLIST_URL: url, VITE_TURNSTILE_SITE_KEY: sitekey } = env;
  if (!url || !sitekey) return undefined;
  return async (signup, challenge, onAsk) => {
    const turnstile_token = await getTurnstileToken(sitekey, challenge, onAsk);
    return (await post(url, { action: "join", turnstile_token, signup })).status === 202;
  };
}

/** Links need only the address, so closing the form never stops people from leaving the list. */
export function linkFollower(env: WaitlistEnv): FollowLink {
  return async (action, token) => {
    const url = env.VITE_WAITLIST_URL;
    if (!url) return "failed";
    try {
      const { status } = await post(url, { action, token });
      if (status === 200) return "done";
      return status === 410 ? "dead" : "failed";
    } catch {
      return "failed";
    }
  };
}

/** The link's token from the address, or null if it was cut off. */
export function readLinkToken(hash: string): string | null {
  return /^#([0-9a-f]{64})$/.exec(hash)?.[1] ?? null;
}
