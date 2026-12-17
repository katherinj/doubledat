import { z } from "zod";
import type { Email } from "./email.ts";

/** What happened to each email. Any not listed are tried again later. */
export type Outcome = { sent: string[]; refused: string[] };

export interface Mailer {
  /** Throws when the whole batch failed. */
  send(emails: Email[]): Promise<Outcome>;
}

/** Sends nothing. Only when WAITLIST_DRY_RUN is set: local stacks, and staging before Postmark is set up. */
export class DryRunMailer implements Mailer {
  send(emails: Email[]): Promise<Outcome> {
    return Promise.resolve({ sent: emails.map((email) => email.id), refused: [] });
  }
}

type Fetch = typeof fetch;

const resultsSchema = z.array(z.looseObject({ ErrorCode: z.number() }));

/** Postmark's "inactive recipient": it bounced before or reported spam, so Postmark won't send to it again. */
const inactiveRecipient = 406;

/** Postmark's batch API. Open and link tracking are off: tracked links would also hand the tokens to Postmark's redirect. */
export class PostmarkMailer implements Mailer {
  constructor(
    private readonly options: { token: string; from: string },
    private readonly fetcher: Fetch = fetch,
  ) {}

  async send(emails: Email[]): Promise<Outcome> {
    const response = await this.fetcher("https://api.postmarkapp.com/email/batch", {
      method: "POST",
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "X-Postmark-Server-Token": this.options.token,
      },
      body: JSON.stringify(emails.map((email) => ({
        From: this.options.from,
        To: email.to,
        Subject: email.subject,
        TextBody: email.text,
        HtmlBody: email.html,
        MessageStream: "outbound",
        TrackOpens: false,
        TrackLinks: "None",
      }))),
      signal: AbortSignal.timeout(30_000),
    });
    if (!response.ok) {
      // The answer can quote an address, so only the status goes in the error.
      await response.body?.cancel();
      throw new Error(`postmark refused the batch: ${response.status}`);
    }
    // One result for each email, in the same order.
    const results = resultsSchema.parse(await response.json());
    if (results.length !== emails.length) throw new Error("postmark answered for another batch");
    const withCode = (code: number) => emails.filter((_, n) => results[n]?.ErrorCode === code).map((email) => email.id);
    return { sent: withCode(0), refused: withCode(inactiveRecipient) };
  }
}
