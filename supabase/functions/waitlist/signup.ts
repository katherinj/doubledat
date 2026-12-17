import { z } from "zod";

// The shape of a signup, as the website sends it (WaitlistSubmission in website/src/waitlist-form.ts). join_waitlist
// checks it all again and is the only one that knows the cities, referral sources and consent versions: a second
// list here could fall behind.

const code = z.string().regex(/^[a-z_]{1,40}$/);
// deno-lint-ignore no-control-regex
const controlCharacters = /[\u0000-\u001f\u007f-\u009f]/;
const placeName = (max: number) =>
  z.string().trim().min(1).max(max).refine((text) => !controlCharacters.test(text), "control characters");

const signupSchema = z.strictObject({
  // The website's own rule, so an address it accepts is never refused here.
  email: z.string().trim().max(254).regex(/^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$/),
  state_code: z.enum(["NY", "NJ", "PA", "OTHER"]),
  city_code: code.nullable(),
  custom_state: placeName(80).nullable(),
  custom_city: placeName(100).nullable(),
  platform: z.enum(["ios", "android", "both"]).nullable(),
  referral_source: code.nullable(),
  adult_confirmed: z.literal(true),
  email_consent: z.literal(true),
  consent_version: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
})
  .refine((s) => (s.state_code === "OTHER") === (s.custom_state !== null), "custom_state goes with OTHER")
  .refine((s) => s.state_code !== "OTHER" || s.city_code === null, "OTHER has no cities")
  .refine((s) => s.custom_city === null || s.state_code === "OTHER" || s.city_code === "other", "city is listed");

export type Signup = z.infer<typeof signupSchema>;

/** From claim_waitlist_emails: 32 random bytes in hex. */
const linkToken = z.string().regex(/^[0-9a-f]{64}$/);

/** The bot check's token stays next to the signup, never in it, so it can't be saved with it. */
export const requestSchema = z.discriminatedUnion("action", [
  z.strictObject({
    action: z.literal("join"),
    turnstile_token: z.string().min(1).max(2048),
    signup: signupSchema,
  }),
  z.strictObject({ action: z.literal("confirm"), token: linkToken }),
  z.strictObject({ action: z.literal("leave"), token: linkToken }),
]);
