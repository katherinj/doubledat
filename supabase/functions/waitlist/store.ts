import { InvalidSignupError, type Step, type WaitlistStore } from "./waitlist.ts";

/** Links are stored and looked up by hash, so a working token never reaches the database or its logs. */
async function sha256(text: string): Promise<string> {
  const hash = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return Array.from(new Uint8Array(hash), (byte) => byte.toString(16).padStart(2, "0")).join("");
}

type RpcResult = PromiseLike<{ data: unknown; error: { code?: string } | null }>;
export type Rpc = (name: string, args: Record<string, unknown>) => RpcResult;

/** The database's functions. Its own messages stop here: they could repeat what someone typed. */
export function waitlistStore(rpc: Rpc, limits: Record<Step, number>): WaitlistStore {
  return {
    async takeSlot(address, step) {
      const { data, error } = await rpc("take_waitlist_slot", {
        p_address: address,
        p_step: step,
        p_max: limits[step],
      });
      if (error || typeof data !== "boolean") throw new Error("limit check failed");
      return data;
    },
    async join(signup) {
      const { error } = await rpc("join_waitlist", {
        p_email: signup.email,
        p_state_code: signup.state_code,
        p_city_code: signup.city_code,
        p_custom_state: signup.custom_state,
        p_custom_city: signup.custom_city,
        p_platform: signup.platform,
        p_referral_source: signup.referral_source,
        p_adult_confirmed: signup.adult_confirmed,
        p_email_consent: signup.email_consent,
        p_consent_version: signup.consent_version,
      });
      if (error?.code === "22023") throw new InvalidSignupError();
      if (error) throw new Error("join failed");
    },
    async useLink(action, token) {
      const { data, error } = await rpc(`${action}_waitlist`, { p_token_hash: await sha256(token) });
      if (error || typeof data !== "boolean") throw new Error("link failed");
      return data;
    },
  };
}
