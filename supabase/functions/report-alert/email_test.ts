import { assert, assertEquals } from "@std/assert";
import { type Report, reportEmail, reportSchema, sqlEditorUrl } from "./email.ts";

const report = (n: number, reason: Report["reason"]): Report => ({
  id: `00000000-0000-4000-8000-00000000000${n}`,
  reason,
  created_at: "2026-12-15T12:00:00Z",
});

Deno.test("an urgent report is marked in the subject and the list", () => {
  const email = reportEmail([report(1, "underage"), report(2, "other")], { appEnv: "production" });
  assertEquals(email.subject, "Urgent: 2 new reports on Double Dat");
  assert(email.text.includes("- URGENT: Seems under 18 (report 00000000-0000-4000-8000-000000000001)"));
  assert(email.text.includes("- Something else (report 00000000-0000-4000-8000-000000000002)"));
});

Deno.test("an ordinary report isn't, and staging says so", () => {
  const email = reportEmail([report(1, "fake_profile")], { appEnv: "staging" });
  assertEquals(email.subject, "[staging] 1 new report on Double Dat");
  assert(!email.text.includes("URGENT"));
});

Deno.test("anything else the database might send never reaches the email", () => {
  const row = { ...report(1, "harassment"), details: "private words", message_body: "hi", first_name: "Ana" };
  const email = reportEmail([reportSchema.parse(row)], { appEnv: "production" });
  for (const secret of ["private words", "hi\n", "Ana"]) assert(!email.text.includes(secret));
});

Deno.test("hosted projects link to their SQL editor", () => {
  const url = sqlEditorUrl("https://abcdefghijklmnopqrst.supabase.co");
  assertEquals(url, "https://supabase.com/dashboard/project/abcdefghijklmnopqrst/sql/new");
  assert(reportEmail([report(1, "other")], { appEnv: "staging", sqlEditorUrl: url }).text.includes(url ?? "missing"));
  assertEquals(sqlEditorUrl("http://127.0.0.1:54321"), undefined);
});
