import { assertEquals, assertRejects } from "@std/assert";
import { createLocalJWKSet, exportJWK, generateKeyPair, type JWTPayload, SignJWT } from "@panva/jose";
import { appCheckVerifier } from "./appcheck.ts";

const project = "123456789012";
const iosApp = "1:123456789012:ios:abc123";
const androidApp = "1:123456789012:android:def456";
const allowed = new Set([iosApp, androidApp]);
const now = new Date("2026-12-15T12:00:00Z");
const nowSeconds = Math.floor(now.getTime() / 1000);

const firebase = await generateKeyPair("RS256");
const stranger = await generateKeyPair("RS256");
const publicJwk = { ...(await exportJWK(firebase.publicKey)), kid: "k1", alg: "RS256" };
const keys = createLocalJWKSet({ keys: [publicJwk] });
const verify = appCheckVerifier(project, allowed, keys, () => now);

function claims(overrides: JWTPayload = {}): JWTPayload {
  return {
    iss: `https://firebaseappcheck.googleapis.com/${project}`,
    aud: [`projects/${project}`, "projects/my-project-id"],
    sub: iosApp,
    iat: nowSeconds - 60,
    exp: nowSeconds + 3600,
    ...overrides,
  };
}

function sign(payload: JWTPayload, opts: { key?: CryptoKey; typ?: string } = {}): Promise<string> {
  return new SignJWT(payload)
    .setProtectedHeader({ alg: "RS256", kid: "k1", typ: opts.typ ?? "JWT" })
    .sign(opts.key ?? firebase.privateKey);
}

Deno.test("a token from the iOS app passes as ios", async () => {
  assertEquals(await verify(await sign(claims())), { appId: iosApp, platform: "ios" });
});

Deno.test("a token from the Android app passes as android", async () => {
  assertEquals(await verify(await sign(claims({ sub: androidApp }))), { appId: androidApp, platform: "android" });
});

Deno.test("a token signed by another key is rejected", async () => {
  await assertRejects(async () => verify(await sign(claims(), { key: stranger.privateKey })));
});

Deno.test("a token for another Firebase project is rejected", async () => {
  await assertRejects(async () => verify(await sign(claims({ aud: ["projects/999"] }))));
  await assertRejects(async () => verify(await sign(claims({ iss: "https://firebaseappcheck.googleapis.com/999" }))));
});

Deno.test("an expired token is rejected", async () => {
  await assertRejects(async () => verify(await sign(claims({ exp: nowSeconds - 1 }))));
});

Deno.test("a token without the JWT type is rejected", async () => {
  await assertRejects(async () => verify(await sign(claims(), { typ: "at+jwt" })));
});

Deno.test("an app that is not on the allow list is rejected", async () => {
  await assertRejects(async () => verify(await sign(claims({ sub: "1:123456789012:ios:fff999" }))));
  await assertRejects(async () => verify(await sign(claims({ sub: "1:123456789012:web:abc123" }))));
});

Deno.test("an unsigned or garbled token is rejected", async () => {
  await assertRejects(() => verify("not-a-token"));
  const [header, payload] = (await sign(claims())).split(".");
  await assertRejects(() => verify(`${header}.${payload}.`));
});
