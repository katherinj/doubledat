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
