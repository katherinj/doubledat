import { z } from "zod";

type Fetch = typeof fetch;

/** The website's widget uses the same action, so a token made for another form is refused. */
export const turnstileAction = "waitlist";

const resultSchema = z.looseObject({
  success: z.boolean(),
  hostname: z.string().optional(),
  action: z.string().optional(),
});

/** Cloudflare's public test keys, which pass or fail everyone. They start with a digit and "x"; real ones with "0x". */
export const isTestSecret = (secret: string) => /^[1-9]x0{20,}/.test(secret);

/** Asks Cloudflare Turnstile whether the form's token is real and was made on our site. Throws if it can't be asked. */
export function turnstileCheck(
  options: { secret: string; hostnames: string[] },
  fetcher: Fetch = fetch,
): (token: string) => Promise<boolean> {
  return async (token) => {
    const response = await fetcher("https://challenges.cloudflare.com/turnstile/v0/siteverify", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ secret: options.secret, response: token }),
      signal: AbortSignal.timeout(10_000),
    });
    if (!response.ok) {
      await response.body?.cancel();
      throw new Error(`turnstile answered ${response.status}`);
    }
    const result = resultSchema.parse(await response.json());
    if (!result.success) return false;
    // Test keys answer with a made-up hostname and no action.
    if (isTestSecret(options.secret)) return true;
    return result.action === turnstileAction && options.hostnames.includes(result.hostname ?? "");
  };
}
