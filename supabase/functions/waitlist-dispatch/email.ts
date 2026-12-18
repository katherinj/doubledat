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

  const title = "You’re almost in!";
  const message = "Confirm your email to join the waitlist. We’ll let you know when Double Dat launches near you.";
  const expiry = "This link expires in 7 days.";
  const footer = "Didn’t sign up or changed your mind?";
  const socials = [
    { label: "Instagram", href: "https://www.instagram.com/doubledatco/" },
    { label: "Facebook", href: "https://www.facebook.com/profile.php?id=61597789678327" },
    { label: "Threads", href: "https://www.threads.com/@doubledatco" },
    { label: "TikTok", href: "https://www.tiktok.com/@doubledatco" },
  ];
  const follow = "Follow Double Dat";
  const socialLinks = socials.map(({ label, href }) =>
    `<a href="${href}" style="display:inline-block;padding:5px 6px;color:#16172b;text-decoration:underline;">${label}</a>`
  ).join(" ");
  const text = [
    title,
    message,
    "",
    "Confirm my email:",
    confirm,
    "",
    expiry,
    "",
    follow,
    ...socials.map(({ label, href }) => `${label}: ${href}`),
    "",
    `${footer} Leave the list:`,
    leave,
  ].join("\n");

  // Public artwork never includes recipient data. Only the two action links carry private fragments.
  const html = `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Double Dat waitlist</title>
</head>
<body style="margin:0;padding:0;background:#f3f5fc;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" bgcolor="#f3f5fc">
    <tr><td align="center" style="padding:24px 10px;">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" bgcolor="#fff6ec"
        style="max-width:540px;border-radius:18px;color:#16172b;font-family:Nunito,Arial,sans-serif;">
        <tr><td align="center" bgcolor="#2f6bff" style="padding:26px 0 12px;border-radius:18px 18px 0 0;border-bottom:3px solid #16172b;">
          <img src="${context.siteUrl}/email/logo.png" width="212" height="56" alt="Double Dat"
            style="display:block;color:#ffffff;font-size:24px;font-weight:bold;">
          <img src="${context.siteUrl}/email/envelope.png" width="144" height="90" alt=""
            style="display:block;margin-top:10px;">
        </td></tr>
        <tr><td align="center" style="padding:32px 24px 24px;">
          <h1 style="margin:0 0 12px;font:700 32px/38px Fredoka,'Arial Rounded MT Bold',Arial,sans-serif;letter-spacing:-1px;">${title}</h1>
          <p style="margin:0 auto;max-width:360px;text-wrap:balance;font-size:16px;line-height:24px;">${message}</p>
          <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center" style="margin:0 auto;">
            <tr><td style="padding:24px 0 20px;">
              <a href="${confirm}" style="display:inline-block;background:#ff2e93;color:#16172b;border:3px solid #16172b;border-radius:18px;box-shadow:3px 5px #16172b;padding:14px 24px;mso-padding-alt:14px 24px;font:700 18px/22px Fredoka,Arial,sans-serif;text-decoration:none;">Confirm my email</a>
            </td></tr>
          </table>
          <p style="margin:0;color:#4a4c63;font-size:14px;line-height:21px;">${expiry}</p>
        </td></tr>
        <tr><td align="center" style="border-top:1px solid #e4d9ce;padding:18px 22px;color:#4a4c63;font-size:14px;line-height:22px;">
          <p style="margin:0;font-weight:bold;color:#16172b;">${follow}</p>
          <p style="margin:0 0 10px;">${socialLinks}</p>
          ${footer} <a href="${leave}" style="color:#16172b;text-decoration:underline;font-weight:bold;white-space:nowrap;">Leave the list</a>
        </td></tr>
      </table>
    </td></tr>
  </table>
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
