import { z } from "zod";

export type Kind = "hard_bounce" | "spam_complaint" | "unsubscribed";
export type Event = { id: string; email: string; kind: Kind };

/** What goes to Sentry. Fixed strings, so an address can't reach the error tracker. */
export type Problem = "invalid_report" | "store_failed";

export type Deps = {
  /** "user:password", as Postmark sends them. It doesn't sign its webhooks. */
  credentials: string;
  /** Through the service-role RPC record_waitlist_event, which ignores an id it has seen. */
  record: (event: Event) => Promise<void>;
  /** Fixed outcomes only. */
  log: (outcome: string) => void;
  report?: (problem: Problem) => void;
};

const address = z.string().min(3).max(254);
const reportSchema = z.discriminatedUnion("RecordType", [
  z.looseObject({ RecordType: z.literal("Bounce"), Type: z.string(), Email: address }),
  z.looseObject({ RecordType: z.literal("SpamComplaint"), Email: address }),
  z.looseObject({
    RecordType: z.literal("SubscriptionChange"),
    Recipient: address,
    SuppressSending: z.boolean(),
    SuppressionReason: z.string().nullish(),
  }),
]);

/** Bounces that mean the address will never work. The others, such as a full mailbox, may pass. */
const permanentBounces = ["HardBounce", "BadEmailAddress"];

/** Who to take off the list and why, or null when the report changes nothing. */
function read(report: z.infer<typeof reportSchema>): Omit<Event, "id"> | null {
  switch (report.RecordType) {
    case "Bounce":
      return permanentBounces.includes(report.Type) ? { email: report.Email, kind: "hard_bounce" } : null;
    case "SpamComplaint":
      return { email: report.Email, kind: "spam_complaint" };
    case "SubscriptionChange": {
      // Switched back on at Postmark: they still need to sign up with us again.
      if (!report.SuppressSending) return null;
      const reasons: Record<string, Kind> = { HardBounce: "hard_bounce", SpamComplaint: "spam_complaint" };
      return { email: report.Recipient, kind: reasons[report.SuppressionReason ?? ""] ?? "unsubscribed" };
    }
  }
}

async function sha256(bytes: Uint8Array<ArrayBuffer>): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", bytes));
}

/** Compares hashes in constant time, so neither the length nor the bytes of the password leak. */
async function authorized(header: string | null, credentials: string): Promise<boolean> {
  const encode = (text: string) => new TextEncoder().encode(text);
  const expected = `Basic ${btoa(String.fromCharCode(...encode(credentials)))}`;
  const [a, b] = await Promise.all([sha256(encode(header ?? "")), sha256(encode(expected))]);
  return a.reduce((diff, byte, n) => diff | (byte ^ (b[n] ?? 0)), 0) === 0;
}

/** A bounce can include the whole email it returned. */
const maxBodyBytes = 1_000_000;

async function readBytes(request: Request): Promise<Uint8Array<ArrayBuffer> | null> {
  const chunks: Uint8Array<ArrayBuffer>[] = [];
  let size = 0;
  for await (const chunk of request.body ?? []) {
    size += chunk.byteLength;
    if (size > maxBodyBytes) return null;
    chunks.push(chunk);
  }
  return new Uint8Array(await new Blob(chunks).arrayBuffer());
}

/**
 * Takes addresses off the list when Postmark reports a permanent bounce, a spam complaint or an opt-out. Postmark
 * retries a 5xx for about an hour and drops a 4xx, so only problems a retry can fix get a 5xx.
 */
export async function handle(request: Request, deps: Deps): Promise<Response> {
  if (!(await authorized(request.headers.get("authorization"), deps.credentials))) {
    await request.body?.cancel();
    return Response.json({ error: "unauthorized" }, { status: 401 });
  }
  if (request.method !== "POST") {
    await request.body?.cancel();
    return Response.json({ error: "method not allowed" }, { status: 405 });
  }

  let body: Uint8Array<ArrayBuffer> | null = null;
  let event: Omit<Event, "id"> | null;
  try {
    body = await readBytes(request);
    event = read(reportSchema.parse(body && JSON.parse(new TextDecoder().decode(body))));
  } catch {
    deps.report?.("invalid_report");
    return Response.json({ error: "invalid report" }, { status: 400 });
  }
  if (!event || !body) {
    deps.log("ignored");
    return Response.json({ ok: true });
  }

  // The same on every retry. Without it, the same report still has the same hash.
  const traceId = request.headers.get("x-pm-webhook-trace-id");
  const id = traceId && traceId.length <= 100
    ? traceId
    : Array.from(await sha256(body), (byte) => byte.toString(16).padStart(2, "0")).join("");
  try {
    await deps.record({ id, ...event });
  } catch {
    deps.report?.("store_failed");
    return Response.json({ error: "unavailable" }, { status: 502 });
  }
  deps.log(event.kind);
  return Response.json({ ok: true });
}
