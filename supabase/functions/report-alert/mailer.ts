import { z } from "zod";
import type { Email } from "./email.ts";

export interface Mailer {
  /** Throws unless the email was accepted for delivery. */
  send(email: Email): Promise<void>;
}

/** Sends nothing. Only when REPORT_ALERT_DRY_RUN is set: local stacks, and staging before Postmark is set up. */
export class DryRunMailer implements Mailer {
  send(): Promise<void> {
    return Promise.resolve();
  }
}

type Fetch = typeof fetch;

const resultSchema = z.looseObject({ ErrorCode: z.number() });

/** Postmark's email API. Open and link tracking are off: an alert needs neither. */
export class PostmarkMailer implements Mailer {
  constructor(
    private readonly options: { token: string; from: string; to: string },
    private readonly fetcher: Fetch = fetch,
  ) {}

  async send(email: Email): Promise<void> {
    const response = await this.fetcher("https://api.postmarkapp.com/email", {
      method: "POST",
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "X-Postmark-Server-Token": this.options.token,
      },
      body: JSON.stringify({
        From: this.options.from,
        To: this.options.to,
        Subject: email.subject,
        TextBody: email.text,
        MessageStream: "outbound",
        TrackOpens: false,
        TrackLinks: "None",
      }),
      signal: AbortSignal.timeout(10_000),
    });
    if (!response.ok) {
      // The answer can quote the address, so only the status goes in the error.
      await response.body?.cancel();
      throw new Error(`postmark refused the email: ${response.status}`);
    }
    const result = resultSchema.parse(await response.json());
    if (result.ErrorCode !== 0) throw new Error(`postmark refused the email: code ${result.ErrorCode}`);
  }
}
