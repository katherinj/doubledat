import { assertEquals } from "@std/assert";
import { duoLabel, pushText } from "./text.ts";
import type { PushRow } from "./rows.ts";

const base: PushRow = {
  id: "00000000-0000-4000-8000-000000000001",
  kind: "match",
  like_id: null,
  match_id: "00000000-0000-4000-8000-000000000002",
  data: { duo_name: null, names: ["Jess", "Priya"] },
  tokens: [],
};

Deno.test("a duo without a name is shown by its people's first names", () => {
  assertEquals(duoLabel({ duo_name: null, names: ["Jess", "Priya"] }), "Jess & Priya");
  assertEquals(duoLabel({ duo_name: "  ", names: ["Jess", "Priya"] }), "Jess & Priya");
  assertEquals(duoLabel({ duo_name: "Taco Night", names: ["Jess", "Priya"] }), "Taco Night");
});

Deno.test("a like asks the friend to veto, naming who liked whom", () => {
  const text = pushText({ ...base, kind: "like_to_veto", data: { ...base.data, actor: "Maya" } });
  assertEquals(text.body, "Maya liked Jess & Priya. Veto?");
});

Deno.test("a veto tells the friend who liked", () => {
  const text = pushText({ ...base, kind: "like_vetoed", data: { ...base.data, actor: "Lou" } });
  assertEquals(text.body, "Lou vetoed your like for Jess & Priya.");
});

Deno.test("a match mentions a new color only when it is new to that person", () => {
  assertEquals(
    pushText({ ...base, data: { ...base.data, new_color: true } }).body,
    "You two matched with Jess & Priya. New color unlocked.",
  );
  assertEquals(
    pushText({ ...base, data: { ...base.data, new_color: false } }).body,
    "You two matched with Jess & Priya.",
  );
  assertEquals(pushText(base).title, "It's a double!");
});

Deno.test("message pushes count messages and never include their text", () => {
  assertEquals(
    pushText({ ...base, kind: "message", data: { ...base.data, count: 1 } }).body,
    "New message in your chat with Jess & Priya",
  );
  assertEquals(
    pushText({ ...base, kind: "message", data: { ...base.data, count: 3 } }).body,
    "3 new messages in your chat with Jess & Priya",
  );
});
