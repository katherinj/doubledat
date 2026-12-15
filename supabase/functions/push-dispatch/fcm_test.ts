import { assert, assertEquals } from "@std/assert";
import { classifyError, fcmBody, HttpFcmClient, type PushMessage, type ServiceAccount, signJwt } from "./fcm.ts";

async function testAccount(): Promise<{ account: ServiceAccount; publicKey: CryptoKey }> {
  const pair = await crypto.subtle.generateKey(
    { name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" },
    true,
    ["sign", "verify"],
  );
  const der = new Uint8Array(await crypto.subtle.exportKey("pkcs8", pair.privateKey));
  let binary = "";
  for (const b of der) binary += String.fromCharCode(b);
  const pem = `-----BEGIN PRIVATE KEY-----\n${btoa(binary)}\n-----END PRIVATE KEY-----\n`;
  return {
    account: {
      project_id: "double-dat-test",
      client_email: "push@double-dat-test.iam.gserviceaccount.com",
      private_key: pem,
    },
    publicKey: pair.publicKey,
  };
}

function fromBase64Url(part: string): Uint8Array<ArrayBuffer> {
  const base64 = part.replace(/-/g, "+").replace(/_/g, "/") + "=".repeat((4 - (part.length % 4)) % 4);
  return Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));
}

const message: PushMessage = {
  device: { token: "device-fid", platform: "ios" },
  text: { title: "It's a double!", body: "You two matched with Jess & Priya." },
  data: { kind: "match", notification_id: "n1" },
};

Deno.test("the service account JWT is signed with its key and asks only for messaging", async () => {
  const { account, publicKey } = await testAccount();
  const jwt = await signJwt(account, 1_800_000_000);
  const [header, claims, signature] = jwt.split(".");
  const valid = await crypto.subtle.verify(
    "RSASSA-PKCS1-v1_5",
    publicKey,
    fromBase64Url(signature),
    new TextEncoder().encode(`${header}.${claims}`),
  );
  assert(valid);
  const body = JSON.parse(new TextDecoder().decode(fromBase64Url(claims)));
  assertEquals(body, {
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: 1_800_000_000,
    exp: 1_800_003_600,
  });
});

Deno.test("a push goes to the project's FCM endpoint with a cached access token", async () => {
  const { account } = await testAccount();
  const calls: { url: string; init?: RequestInit }[] = [];
  const fetcher = (input: string | URL | Request, init?: RequestInit): Promise<Response> => {
    const url = String(input);
    calls.push({ url, init });
    if (url.startsWith("https://oauth2.googleapis.com/")) {
      return Promise.resolve(Response.json({ access_token: "access-1", expires_in: 3600 }));
    }
    return Promise.resolve(Response.json({ name: "projects/double-dat-test/messages/1" }));
  };
  const client = new HttpFcmClient(account, fetcher as typeof fetch, () => 1_800_000_000_000);

  assertEquals(await client.send(message), "sent");
  assertEquals(await client.send(message), "sent");

  assertEquals(calls.filter((c) => c.url.startsWith("https://oauth2")).length, 1, "the token is reused");
  const send = calls[1];
  assertEquals(send.url, "https://fcm.googleapis.com/v1/projects/double-dat-test/messages:send");
  assertEquals(new Headers(send.init?.headers).get("Authorization"), "Bearer access-1");
  const sent = JSON.parse(String(send.init?.body)).message;
  assertEquals(sent.fid, "device-fid");
  assertEquals("token" in sent, false, "the deprecated token target is not sent");
});

Deno.test("FCM errors become dead devices or retries", () => {
  const unregistered = JSON.stringify({
    error: {
      status: "NOT_FOUND",
      details: [{ "@type": "type.googleapis.com/google.firebase.fcm.v1.FcmError", errorCode: "UNREGISTERED" }],
    },
  });
  assertEquals(classifyError(404, unregistered), "dead");
  assertEquals(classifyError(400, JSON.stringify({ error: { status: "INVALID_ARGUMENT" } })), "dead");
  assertEquals(classifyError(429, JSON.stringify({ error: { status: "RESOURCE_EXHAUSTED" } })), "retry");
  assertEquals(classifyError(503, "<html>"), "retry");
});

Deno.test("message pushes group by chat on both platforms", () => {
  const body = fcmBody({ ...message, thread: "match-1" });
  assertEquals(body.android, { collapse_key: "match-1" });
  assertEquals(body.apns, { headers: { "apns-collapse-id": "match-1" }, payload: { aps: { "thread-id": "match-1" } } });
  assertEquals(fcmBody(message).apns, undefined);
});
