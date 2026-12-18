import { assert, assertEquals } from "@std/assert";
import { confirmationEmail } from "./email.ts";

const claim = {
  id: "f1000000-0000-4000-8000-000000000001",
  email: "waitlist+test@example.com",
  confirm_token: "a".repeat(64),
  leave_token: "b".repeat(64),
};

Deno.test("both versions of the email hold both links, with the tokens after #", () => {
  const email = confirmationEmail(claim, { siteUrl: "https://doubledat.example", appEnv: "production" });
  assertEquals(email.id, claim.id);
  assertEquals(email.to, claim.email);
  assertEquals(email.subject, "Confirm your spot on the Double Dat waitlist");
  for (const body of [email.text, email.html]) {
    assert(body.includes(`https://doubledat.example/waitlist/confirm/#${claim.confirm_token}`));
    assert(body.includes(`https://doubledat.example/waitlist/leave/#${claim.leave_token}`));
    // An address never goes in a link, or anywhere else in the email.
    assert(!body.includes("example.com"));
  }
});

Deno.test("emails from a test project say so", () => {
  const email = confirmationEmail(claim, { siteUrl: "https://doubledat.example", appEnv: "staging" });
  assertEquals(email.subject, "[staging] Confirm your spot on the Double Dat waitlist");
});

Deno.test("Love Letter keeps the action and expiry readable without images", () => {
  const { html, text } = confirmationEmail(claim, { siteUrl: "https://doubledat.example", appEnv: "production" });
  for (const body of [html, text]) {
    assert(body.includes("You’re almost in!"));
    assert(body.includes("This link expires in 7 days."));
    assert(body.includes("Confirm my email"));
    assert(body.includes("Leave the list"));
  }
  assert(html.includes('alt="Double Dat"'));
  assertEquals(Array.from(html.matchAll(/<img[^>]*src="([^"]+)"/g), (match) => match[1]), [
    "https://doubledat.example/email/logo.png",
    "https://doubledat.example/email/envelope.png",
  ]);
  for (const [action, token] of [["confirm", claim.confirm_token], ["leave", claim.leave_token]]) {
    assert(html.includes(`href="https://doubledat.example/waitlist/${action}/#${token}"`));
  }
});

Deno.test("both email formats link directly to the four public social profiles", () => {
  const { html, text } = confirmationEmail(claim, { siteUrl: "https://doubledat.example", appEnv: "production" });
  for (
    const url of [
      "https://www.instagram.com/doubledatco/",
      "https://www.facebook.com/profile.php?id=61597789678327",
      "https://www.threads.com/@doubledatco",
      "https://www.tiktok.com/@doubledatco",
    ]
  ) {
    assert(html.includes(`href="${url}"`));
    assert(text.split("\n").some((line) => line.endsWith(url)));
  }
});
