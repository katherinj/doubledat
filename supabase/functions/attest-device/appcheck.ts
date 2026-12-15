import { createRemoteJWKSet, jwtVerify, type JWTVerifyGetKey } from "@panva/jose";
import { z } from "zod";

/** Firebase's App Check signing keys. They rotate: never hard-code them; cache for at most 6 hours. */
export const appCheckJwksUrl = "https://firebaseappcheck.googleapis.com/v1/jwks";
const sixHoursMs = 6 * 60 * 60 * 1000;

export function remoteAppCheckKeys(): JWTVerifyGetKey {
  return createRemoteJWKSet(new URL(appCheckJwksUrl), { cacheMaxAge: sixHoursMs });
}

/** A Firebase app ID names its platform: 1:<project number>:ios:<hex> or 1:<project number>:android:<hex>. */
const appIdSchema = z.string().regex(/^1:[0-9]{1,20}:(ios|android):[0-9a-f]{1,64}$/);

export type Platform = "ios" | "android";

export type AppCheckResult = { appId: string; platform: Platform };

/** Checks App Check tokens for one Firebase project. */
export type AppCheckVerifier = (token: string) => Promise<AppCheckResult>;

/**
 * Verifies an App Check token the way Firebase documents for a custom backend: an RS256 signature from the
 * App Check keys, typ JWT, the project's issuer and audience, not expired, and a subject (the app ID) on the
 * allow list. Throws on anything else.
 */
export function appCheckVerifier(
  projectNumber: string,
  allowedAppIds: ReadonlySet<string>,
  keys: JWTVerifyGetKey,
  now?: () => Date,
): AppCheckVerifier {
  return async (token) => {
    const { payload } = await jwtVerify(token, keys, {
      algorithms: ["RS256"],
      typ: "JWT",
      issuer: `https://firebaseappcheck.googleapis.com/${projectNumber}`,
      audience: `projects/${projectNumber}`,
      requiredClaims: ["exp", "sub"],
      currentDate: now?.(),
    });
    const appId = appIdSchema.parse(payload.sub);
    if (!allowedAppIds.has(appId)) throw new Error("app not allowed");
    return { appId, platform: appId.includes(":ios:") ? "ios" : "android" };
  };
}
