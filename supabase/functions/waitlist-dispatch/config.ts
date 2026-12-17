export type Config = {
  secret: string;
  siteUrl: string;
  appEnv: string;
  postmark: { token: string; from: string } | null;
};

/** Reads the function's settings. Throws, so the function doesn't start, when one is missing or unsafe. */
export function readConfig(get: (name: string) => string | undefined): Config {
  const required = (name: string) => {
    const value = get(name)?.trim();
    if (!value) throw new Error(`missing ${name}`);
    return value;
  };
  const hosted = new URL(required("SUPABASE_URL")).protocol === "https:";
  const site = new URL(required("WAITLIST_SITE_URL"));
  if (hosted && site.protocol !== "https:") throw new Error("WAITLIST_SITE_URL must use https");
  const secret = required("WAITLIST_DISPATCH_SECRET");
  if (secret.length < 32) throw new Error("WAITLIST_DISPATCH_SECRET is too short");

  const appEnv = get("APP_ENV") ?? "local";
  const dryRun = get("WAITLIST_DRY_RUN") === "true";
  // It would mark real people's emails as sent.
  if (dryRun && appEnv === "production") throw new Error("WAITLIST_DRY_RUN is on in production");
  return {
    secret,
    siteUrl: site.origin,
    appEnv,
    postmark: dryRun ? null : { token: required("POSTMARK_SERVER_TOKEN"), from: required("WAITLIST_FROM") },
  };
}
