import { assertEquals, assertThrows } from "@std/assert";
import { readConfig } from "./config.ts";

const hosted = {
  SUPABASE_URL: "https://abcdefghijklmnopqrst.supabase.co",
  WAITLIST_ORIGINS: "https://doubledat.example, https://www.doubledat.example/",
  TURNSTILE_SECRET_KEY: "0xsecret",
};
const read = (values: Record<string, string | undefined>) => readConfig((name) => values[name]);

Deno.test("reads origins and the default limits", () => {
  assertEquals(read(hosted), {
    origins: ["https://doubledat.example", "https://www.doubledat.example"],
    hostnames: ["doubledat.example", "www.doubledat.example"],
    turnstileSecret: "0xsecret",
    limits: { try: 100, signup: 20 },
  });
  assertEquals(read({ ...hosted, WAITLIST_SIGNUPS_PER_HOUR: "200" }).limits, { try: 100, signup: 200 });
});

Deno.test("doesn't start with a missing or unsafe setting", () => {
  for (const name of Object.keys(hosted)) {
    assertThrows(() => read({ ...hosted, [name]: " " }), Error, `missing ${name}`);
  }
  assertThrows(() => read({ ...hosted, WAITLIST_ORIGINS: "http://localhost:4173" }), Error, "https");
  for (const value of ["", "0", "-1", "1.5", "lots", "10001"]) {
    assertThrows(() => read({ ...hosted, WAITLIST_TRIES_PER_HOUR: value }), Error, "invalid", value);
  }
});

Deno.test("Cloudflare's test keys work on a local stack only", () => {
  const test = { ...hosted, TURNSTILE_SECRET_KEY: "1x0000000000000000000000000000000AA" };
  assertThrows(() => read(test), Error, "test key");
  const local = { ...test, SUPABASE_URL: "http://kong:8000", WAITLIST_ORIGINS: "http://localhost:4173" };
  assertEquals(read(local).hostnames, ["localhost"]);
});
