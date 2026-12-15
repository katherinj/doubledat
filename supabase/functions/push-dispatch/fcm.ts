import { z } from "zod";
import type { Device } from "./rows.ts";
import type { PushText } from "./text.ts";

/** One push to one device. [data] is ids and the kind only, so the app can open the right screen. */
export type PushMessage = { device: Device; text: PushText; data: Record<string, string>; thread?: string };

/** sent: delivered to FCM. dead: the device registration is gone for good. retry: try again later. */
export type SendResult = "sent" | "dead" | "retry";

export interface FcmClient {
  send(message: PushMessage): Promise<SendResult>;
}

/** Sends nothing and says every push was delivered. Only when PUSH_DRY_RUN is set: local stacks and tests. */
export class DryRunFcmClient implements FcmClient {
  readonly sent: PushMessage[] = [];

  send(message: PushMessage): Promise<SendResult> {
    this.sent.push(message);
    return Promise.resolve("sent");
  }
}

/** A Firebase service account key (FIREBASE_SERVICE_ACCOUNT, a Supabase secret). */
export const serviceAccountSchema = z.object({
  project_id: z.string().min(1),
  client_email: z.email(),
  private_key: z.string().includes("PRIVATE KEY"),
});

export type ServiceAccount = z.infer<typeof serviceAccountSchema>;

type Fetch = typeof fetch;

const tokenUrl = "https://oauth2.googleapis.com/token";
const scope = "https://www.googleapis.com/auth/firebase.messaging";

/** FCM HTTP v1 with a service account: signs a short-lived JWT, swaps it for an access token, then sends. */
export class HttpFcmClient implements FcmClient {
  #token: { value: string; expiresAt: number } | undefined;

  constructor(
    private readonly account: ServiceAccount,
    private readonly fetcher: Fetch = fetch,
    private readonly now: () => number = Date.now,
  ) {}

  async send(message: PushMessage): Promise<SendResult> {
    const accessToken = await this.#accessToken();
    const response = await this.fetcher(
      `https://fcm.googleapis.com/v1/projects/${this.account.project_id}/messages:send`,
      {
        method: "POST",
        headers: { "Authorization": `Bearer ${accessToken}`, "Content-Type": "application/json" },
        body: JSON.stringify({ message: fcmBody(message) }),
      },
    );
    if (response.ok) {
      await response.body?.cancel();
      return "sent";
    }
    return classifyError(response.status, await response.text());
  }

  async #accessToken(): Promise<string> {
    const nowSeconds = Math.floor(this.now() / 1000);
    if (this.#token && this.#token.expiresAt - 60 > nowSeconds) return this.#token.value;

    const assertion = await signJwt(this.account, nowSeconds);
    const response = await this.fetcher(tokenUrl, {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
    });
    if (!response.ok) {
      await response.body?.cancel();
      throw new Error(`token request failed: ${response.status}`);
    }
    const token = z.object({ access_token: z.string().min(1), expires_in: z.number().int().positive() })
      .parse(await response.json());
    this.#token = { value: token.access_token, expiresAt: nowSeconds + token.expires_in };
    return token.access_token;
  }
}

export function fcmBody(message: PushMessage): Record<string, unknown> {
  return {
    // The stored device token is a Firebase Installation ID; FCM rejects legacy registration tokens here.
    fid: message.device.token,
    notification: { title: message.text.title, body: message.text.body },
    data: message.data,
    ...(message.thread
      ? {
        android: { collapse_key: message.thread },
        apns: { headers: { "apns-collapse-id": message.thread }, payload: { aps: { "thread-id": message.thread } } },
      }
      : {}),
  };
}

const errorSchema = z.object({
  error: z.object({
    status: z.string().optional(),
    details: z.array(z.looseObject({ errorCode: z.string().optional() })).optional(),
  }),
});

/**
 * FCM says an installation is gone with UNREGISTERED (404) or INVALID_ARGUMENT (400). The second also covers a bad
 * payload, so it only means a dead device because fcmBody always builds a valid one.
 */
export function classifyError(status: number, body: string): SendResult {
  let parsed: z.infer<typeof errorSchema> | undefined;
  try {
    parsed = errorSchema.parse(JSON.parse(body));
  } catch {
    parsed = undefined;
  }
  const codes = parsed?.error.details?.map((d) => d.errorCode) ?? [];
  if (codes.includes("UNREGISTERED") || status === 404) return "dead";
  if (status === 400 && (codes.includes("INVALID_ARGUMENT") || parsed?.error.status === "INVALID_ARGUMENT")) {
    return "dead";
  }
  return "retry";
}

function base64Url(bytes: Uint8Array | string): string {
  const raw = typeof bytes === "string" ? new TextEncoder().encode(bytes) : bytes;
  let binary = "";
  for (const b of raw) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemToDer(pem: string): Uint8Array<ArrayBuffer> {
  const base64 = pem.replace(/-----(BEGIN|END) PRIVATE KEY-----/g, "").replace(/\s+/g, "");
  const binary = atob(base64);
  return Uint8Array.from(binary, (c) => c.charCodeAt(0));
}

export async function signJwt(account: ServiceAccount, nowSeconds: number): Promise<string> {
  const header = base64Url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = base64Url(JSON.stringify({
    iss: account.client_email,
    scope,
    aud: tokenUrl,
    iat: nowSeconds,
    exp: nowSeconds + 3600,
  }));
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(account.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(`${header}.${claims}`));
  return `${header}.${claims}.${base64Url(new Uint8Array(signature))}`;
}
