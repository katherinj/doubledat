// push-dispatch: sends due notifications from public.notifications as FCM pushes (DD-TDD-001 sections 7 and 8).
// Woken by the database (pg_net, every minute and after new notifications) with the x-dispatch-secret header.
import { createClient } from "@supabase/supabase-js";
import { DryRunFcmClient, type FcmClient, HttpFcmClient, serviceAccountSchema } from "./fcm.ts";
import { handle, type PushStore } from "./dispatch.ts";

function required(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing ${name}`);
  return value;
}

const supabase = createClient(required("SUPABASE_URL"), required("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});

const store: PushStore = {
  async claim(limit) {
    const { data, error } = await supabase.rpc("claim_push_batch", { p_limit: limit });
    if (error) throw new Error("claim failed");
    return Array.isArray(data) ? data : [];
  },
  async finish(sent, deadTokens) {
    const { error } = await supabase.rpc("finish_push", { p_sent: sent, p_dead_tokens: deadTokens });
    if (error) throw new Error("finish failed");
  },
};

function fcmClient(): FcmClient {
  const account = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (account) return new HttpFcmClient(serviceAccountSchema.parse(JSON.parse(account)));
  if (Deno.env.get("PUSH_DRY_RUN") === "true") return new DryRunFcmClient();
  throw new Error("missing FIREBASE_SERVICE_ACCOUNT (or PUSH_DRY_RUN=true for a local stack)");
}

const deps = {
  secret: required("PUSH_DISPATCH_SECRET"),
  store,
  fcm: fcmClient(),
  log: (summary: Record<string, number>) => console.log(JSON.stringify({ fn: "push-dispatch", ...summary })),
};

Deno.serve((request) => handle(request, deps));
