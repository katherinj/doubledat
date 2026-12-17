import { assert, assertEquals } from "@std/assert";
import { readJson } from "./body.ts";

const request = (body: BodyInit) => new Request("http://localhost", { method: "POST", body });

Deno.test("reads JSON up to the limit, counted in bytes", async () => {
  assertEquals(await readJson(request('"é"'), 4), "é");
  assertEquals(await readJson(request('"é"'), 3), undefined);
});

Deno.test("stops reading a body that never ends", async () => {
  let sent = 0;
  let cancelled = false;
  const endless = new ReadableStream<Uint8Array>({
    pull(controller) {
      sent++;
      controller.enqueue(new Uint8Array(1000));
    },
    cancel() {
      cancelled = true;
    },
  });
  assertEquals(await readJson(request(endless), 5000), undefined);
  assert(cancelled);
  assert(sent < 20);
});
