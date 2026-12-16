import { z } from "zod";

/** A waiting report from claim_report_alerts (supabase/migrations/20261224000000_report_alerts.sql). */
export const reportSchema = z.object({
  id: z.uuid(),
  reason: z.enum(["underage", "fake_profile", "harassment", "inappropriate", "safety", "other"]),
  created_at: z.string().min(1),
});

export type Report = z.infer<typeof reportSchema>;

export type Email = { subject: string; text: string };

const labels: Record<Report["reason"], string> = {
  underage: "Seems under 18",
  safety: "Safety concern",
  harassment: "Harassment or hate",
  inappropriate: "Inappropriate content",
  fake_profile: "Fake profile",
  other: "Something else",
};

const isUrgent = (report: Report) => report.reason === "underage" || report.reason === "safety";

/**
 * One email about every claimed report: ids and reasons only. Who was reported, by whom and what they said stay in
 * the database, because email is stored by others and shows on lock screens.
 */
export function reportEmail(reports: Report[], context: { appEnv: string; sqlEditorUrl?: string }): Email {
  const urgent = reports.filter(isUrgent).length;
  const count = reports.length === 1 ? "1 new report" : `${reports.length} new reports`;
  const environment = context.appEnv === "production" ? "" : `[${context.appEnv}] `;
  const subject = `${environment}${urgent > 0 ? "Urgent: " : ""}${count} on Double Dat`;

  const lines = reports.map((r) => `- ${isUrgent(r) ? "URGENT: " : ""}${labels[r.reason]} (report ${r.id})`);
  const text = [
    urgent > 0 ? "Please review the urgent ones today." : "Please review within 24 hours.",
    "",
    ...lines,
    "",
    "To see them, run this in the Supabase SQL editor:",
    "  select * from private.report_queue;",
    ...(context.sqlEditorUrl ? [context.sqlEditorUrl] : []),
    "",
    "What to do next: docs/moderation.md",
  ].join("\n");
  return { subject, text };
}

/** The dashboard's SQL editor for a hosted project, or undefined for a local stack. */
export function sqlEditorUrl(supabaseUrl: string): string | undefined {
  const ref = /^https:\/\/([a-z]{20})\.supabase\.co\/?$/.exec(supabaseUrl)?.[1];
  return ref && `https://supabase.com/dashboard/project/${ref}/sql/new`;
}
