import { isTestSecret } from "./turnstile.ts";

export type Config = {
  origins: string[];
  hostnames: string[];
  turnstileSecret: string;
  limits: { try: number; signup: number };
};

/** Requests an hour from one network: every request, and those that pass the bot check. A campus is one network. */
const defaultLimits = { try: 100, signup: 20 };

function limit(name: string, value: string | undefined, fallback: number): number {
  if (value === undefined) return fallback;
  const number = Number(value);
  if (!Number.isInteger(number) || number < 1 || number > 10_000) throw new Error(`invalid ${name}`);
  return number;
}

/** Reads the function's settings. Throws, so the function doesn't start, when one is missing or unsafe. */
export function readConfig(get: (name: string) => string | undefined): Config {
  const required = (name: string) => {
    const value = get(name)?.trim();
    if (!value) throw new Error(`missing ${name}`);
    return value;
  };
  const hosted = new URL(required("SUPABASE_URL")).protocol === "https:";

  const urls = required("WAITLIST_ORIGINS").split(",").map((origin) => new URL(origin.trim()));
  if (hosted && urls.some((url) => url.protocol !== "https:")) throw new Error("WAITLIST_ORIGINS must use https");

  const turnstileSecret = required("TURNSTILE_SECRET_KEY");
  if (hosted && isTestSecret(turnstileSecret)) throw new Error("TURNSTILE_SECRET_KEY is a test key");

  return {
    origins: urls.map((url) => url.origin),
    hostnames: urls.map((url) => url.hostname),
    turnstileSecret,
    limits: {
      try: limit("WAITLIST_TRIES_PER_HOUR", get("WAITLIST_TRIES_PER_HOUR"), defaultLimits.try),
      signup: limit("WAITLIST_SIGNUPS_PER_HOUR", get("WAITLIST_SIGNUPS_PER_HOUR"), defaultLimits.signup),
    },
  };
}
