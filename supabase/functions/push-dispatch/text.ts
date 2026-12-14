import type { PushRow } from "./rows.ts";

/** What a push says. Names only: never message text, orientation or location. */
export type PushText = { title: string; body: string };

/** The other duo as people see it: its name, or "Jess & Priya". */
export function duoLabel(data: PushRow["data"]): string {
  const name = data.duo_name?.trim();
  if (name) return name;
  return data.names.join(" & ");
}

export function pushText(row: PushRow): PushText {
  const other = duoLabel(row.data);
  const actor = row.data.actor ?? "Your friend";
  switch (row.kind) {
    case "like_to_veto":
      return { title: "Double Dat", body: `${actor} liked ${other}. Veto?` };
    case "like_vetoed":
      return { title: "Double Dat", body: `${actor} vetoed your like for ${other}.` };
    case "match":
      return {
        title: "It's a double!",
        body: row.data.new_color
          ? `You two matched with ${other}. New color unlocked.`
          : `You two matched with ${other}.`,
      };
    case "message": {
      const count = row.data.count ?? 1;
      return {
        title: "Double Dat",
        body: count === 1
          ? `New message in your chat with ${other}`
          : `${count} new messages in your chat with ${other}`,
      };
    }
  }
}
