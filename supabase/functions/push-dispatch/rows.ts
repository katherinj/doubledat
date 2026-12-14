import { z } from "zod";

/** A device to push to, as claim_push_batch returns it. */
export const deviceSchema = z.object({
  token: z.string().min(1).max(4096),
  platform: z.enum(["ios", "android"]),
});

/** A due notification from claim_push_batch (supabase/migrations/20261218000000_notifications.sql). */
export const pushRowSchema = z.object({
  id: z.uuid(),
  kind: z.enum(["like_to_veto", "like_vetoed", "match", "message"]),
  like_id: z.uuid().nullable(),
  match_id: z.uuid().nullable(),
  data: z.object({
    duo_name: z.string().nullable().optional(),
    names: z.array(z.string()).max(2),
    actor: z.string().nullable().optional(),
    count: z.number().int().positive().optional(),
    mix_color: z.string().optional(),
    new_color: z.boolean().optional(),
  }),
  tokens: z.array(deviceSchema),
});

export type Device = z.infer<typeof deviceSchema>;
export type PushRow = z.infer<typeof pushRowSchema>;

/** What the caller may send: an optional batch size. */
export const requestSchema = z.strictObject({
  limit: z.number().int().min(1).max(500).optional(),
});
