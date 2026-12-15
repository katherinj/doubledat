// attest-device: records that a signed-in user's device passed Firebase App Check (App Attest on iOS, Play
// Integrity on Android) before they can create a profile (DD-TDD-001 sections 7 and 10).
// Secrets: FIREBASE_PROJECT_NUMBER and FIREBASE_APP_IDS (comma-separated). Without them every call gets 503,
// which is fine while the database's attestation_required setting is off.
import { createClient } from "@supabase/supabase-js";
import { appCheckVerifier, remoteAppCheckKeys } from "./appcheck.ts";
import { type AttestationStore, handle, RateLimitedError } from "./attest.ts";

function required(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing ${name}`);
  return value;
}

const supabase = createClient(required("SUPABASE_URL"), required("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});

const store: AttestationStore = {
  async record(userId, platform, appId) {
    const { error } = await supabase.rpc("record_attestation", {
      p_user: userId,
      p_platform: platform,
      p_app_id: appId,
    });
    if (error?.code === "54000") throw new RateLimitedError();
    if (error) throw new Error("record failed");
  },
};

const projectNumber = Deno.env.get("FIREBASE_PROJECT_NUMBER") ?? "";
const appIds = new Set(
  (Deno.env.get("FIREBASE_APP_IDS") ?? "").split(",").map((id) => id.trim()).filter((id) => id !== ""),
);
const verifyAppCheck = /^[0-9]{1,20}$/.test(projectNumber) && appIds.size > 0
  ? appCheckVerifier(projectNumber, appIds, remoteAppCheckKeys())
  : null;

const deps = {
  userIdFor: async (accessToken: string) => {
    const { data, error } = await supabase.auth.getUser(accessToken);
    return error ? null : data.user?.id ?? null;
  },
  verifyAppCheck,
  store,
  log: (outcome: string) => console.log(JSON.stringify({ fn: "attest-device", outcome })),
};

Deno.serve((request) => handle(request, deps));
