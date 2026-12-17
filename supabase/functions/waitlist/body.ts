/** Reads a JSON body of at most `maxBytes`. Undefined if it is longer or isn't JSON; stops reading at the limit. */
export async function readJson(request: Request, maxBytes: number): Promise<unknown> {
  if (!request.body) return undefined;
  const chunks: Uint8Array<ArrayBuffer>[] = [];
  let size = 0;
  try {
    // Leaving the loop early cancels the rest. content-length isn't used: the sender writes it.
    for await (const chunk of request.body) {
      size += chunk.byteLength;
      if (size > maxBytes) return undefined;
      chunks.push(chunk);
    }
    return JSON.parse(await new Blob(chunks).text());
  } catch {
    return undefined;
  }
}
