import { z } from "zod";

/** A claimed email from claim_waitlist_emails (supabase/migrations/20261228020000_waitlist_emails.sql). */
export const claimSchema = z.object({
  id: z.uuid(),
  email: z.string().min(3).max(254),
  confirm_token: z.string().regex(/^[0-9a-f]{64}$/),
  leave_token: z.string().regex(/^[0-9a-f]{64}$/),
});

export type Claim = z.infer<typeof claimSchema>;

export type Email = { id: string; to: string; subject: string; text: string; html: string };

/**
 * Asks someone to confirm their signup. Anyone can type anyone's address into the form, so nothing that was typed
 * is repeated here: the email would otherwise carry a stranger's words.
 *
 * Tokens come after "#", which browsers don't send to the website's server or to other sites.
 */
export function confirmationEmail(claim: Claim, context: { siteUrl: string; appEnv: string }): Email {
  const confirm = `${context.siteUrl}/waitlist/confirm/#${claim.confirm_token}`;
  const leave = `${context.siteUrl}/waitlist/leave/#${claim.leave_token}`;
  const environment = context.appEnv === "production" ? "" : `[${context.appEnv}] `;

  const text = [
    "One more step to save your spot on the Double Dat waitlist: confirm your email.",
    "",
    confirm,
    "",
    "The link works for 7 days. We'll email you when Double Dat launches near you.",
    "",
    "Didn't ask for this, or changed your mind? Leave the list anytime:",
    leave,
  ].join("\n");

  // The site URL is our own setting and the tokens are hex, so nothing here needs escaping.
  const html = `<!doctype html>
<html lang="en">
  <body style="margin:0;padding:24px;background:#FFF8FB;font-family:Nunito,Arial,sans-serif;color:#2B2D42;">
    <p style="font-size:16px;line-height:24px;margin:0 0 24px;">One more step to save your spot on the Double Dat waitlist:</p>
    <p style="margin:0 0 24px;">
      <a href="${confirm}" style="display:inline-block;padding:14px 24px;border-radius:24px;background:#2B2D42;color:#FFFFFF;font-size:16px;line-height:20px;font-weight:700;text-decoration:none;">Confirm your email</a>
    </p>
    <p style="font-size:14px;line-height:20px;color:#5C5F73;margin:0 0 16px;">
      The link works for 7 days. We'll email you when Double Dat launches near you.
    </p>
    <p style="font-size:14px;line-height:20px;color:#5C5F73;margin:0;">
      Didn't ask for this, or changed your mind? <a href="${leave}" style="color:#2B2D42;">Leave the list</a> anytime.
    </p>
  </body>
</html>
`;
  return {
    id: claim.id,
    to: claim.email,
    subject: `${environment}Confirm your spot on the Double Dat waitlist`,
    text,
    html,
  };
}
