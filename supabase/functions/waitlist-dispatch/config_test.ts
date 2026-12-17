import { assertEquals, assertThrows } from "@std/assert";
import { readConfig } from "./config.ts";

const hosted = {
  SUPABASE_URL: "https://abcdefghijklmnopqrst.supabase.co",
  WAITLIST_SITE_URL: "https://doubledat.example/",
  WAITLIST_DISPATCH_SECRET: "s".repeat(64),
  POSTMARK_SERVER_TOKEN: "token",
  WAITLIST_FROM: "hello@doubledat.example",
};
const read = (values: Record<string, string | undefined>) => readConfig((name) => values[name]);

Deno.test("reads the settings", () => {
  assertEquals(read({ ...hosted, APP_ENV: "production" }), {
    secret: "s".repeat(64),
    siteUrl: "https://doubledat.example",
    appEnv: "production",
    postmark: { token: "token", from: "hello@doubledat.example" },
  });
});

Deno.test("doesn't start with a missing or unsafe setting", () => {
  for (const name of Object.keys(hosted)) assertThrows(() => read({ ...hosted, [name]: "" }), Error, `missing ${name}`);
  assertThrows(() => read({ ...hosted, WAITLIST_SITE_URL: "http://doubledat.example" }), Error, "https");
  assertThrows(() => read({ ...hosted, WAITLIST_DISPATCH_SECRET: "short" }), Error, "too short");
});

Deno.test("a dry run needs no Postmark, and never happens in production", () => {
  const dry = { ...hosted, POSTMARK_SERVER_TOKEN: undefined, WAITLIST_DRY_RUN: "true" };
  assertEquals(read(dry).postmark, null);
  assertThrows(() => read({ ...dry, APP_ENV: "production" }), Error, "WAITLIST_DRY_RUN");
});
