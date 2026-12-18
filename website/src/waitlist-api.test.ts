import { preloadTurnstile, turnstileScript } from "./turnstile";
import { isWaitlistOpen, linkFollower, readLinkToken, waitlistSender } from "./waitlist-api";
import type { WaitlistSubmission } from "./waitlist-form";

const url = "https://api.example.test/waitlist";
const env = { VITE_WAITLIST_URL: url, VITE_TURNSTILE_SITE_KEY: "site-key" };
const signup: WaitlistSubmission = {
  email: "friend@example.test",
  state_code: "NY",
  city_code: null,
  custom_state: null,
  custom_city: null,
  platform: null,
  referral_source: null,
  adult_confirmed: true,
  email_consent: true,
  consent_version: "2026-12-19",
};
const token = "ab".repeat(32);

const fetchMock = vi.fn<typeof fetch>();
const turnstile = { render: vi.fn(), remove: vi.fn() };
const answer = (status: number) => fetchMock.mockResolvedValue(new Response("{}", { status }));
const script = () => document.querySelector<HTMLScriptElement>(`script[src="${turnstileScript}"]`);

beforeEach(() => {
  vi.stubGlobal("fetch", fetchMock);
  turnstile.render.mockImplementation((_box, options) => {
    queueMicrotask(() => options.callback("bot-token"));
    return "widget";
  });
});
afterEach(() => {
  vi.unstubAllGlobals();
  vi.resetAllMocks();
});

describe("opening the waitlist", () => {
  it("needs both settings", () => {
    expect(isWaitlistOpen({})).toBe(false);
    expect(isWaitlistOpen({ VITE_WAITLIST_URL: url })).toBe(false);
    expect(isWaitlistOpen({ VITE_TURNSTILE_SITE_KEY: "site-key" })).toBe(false);
    expect(isWaitlistOpen(env)).toBe(true);
    expect(waitlistSender({ VITE_WAITLIST_URL: url })).toBeUndefined();
    expect(waitlistSender({ VITE_TURNSTILE_SITE_KEY: "site-key" })).toBeUndefined();
  });
});

describe("sending a signup", () => {
  const send = waitlistSender(env)!;
  const box = document.createElement("div");
  const onAsk = vi.fn();

  it("reuses a pending download and retries a failed preload without starting a challenge", async () => {
    preloadTurnstile();
    const pending = script();
    expect(pending).not.toBeNull();
    preloadTurnstile();
    expect(document.querySelectorAll(`script[src="${turnstileScript}"]`)).toHaveLength(1);
    pending?.dispatchEvent(new Event("error"));
    await Promise.resolve();
    expect(turnstile.render).not.toHaveBeenCalled();
    expect(fetchMock).not.toHaveBeenCalled();

    const retry = expect(send(signup, box, onAsk)).rejects.toThrow();
    expect(script()).not.toBe(pending);
    script()?.dispatchEvent(new Event("error"));
    await retry;
  });

  it("fails without sending anything when the bot check can't load, and loads it again next time", async () => {
    expect(script()).toBeNull();
    const first = expect(send(signup, box, onAsk)).rejects.toThrow();
    script()?.dispatchEvent(new Event("error"));
    await first;
    expect(script()).toBeNull();
    expect(fetchMock).not.toHaveBeenCalled();

    answer(202);
    preloadTurnstile();
    const pending = script();
    const second = send(signup, box, onAsk);
    expect(script()).toBe(pending);
    vi.stubGlobal("turnstile", turnstile);
    script()?.dispatchEvent(new Event("load"));
    expect(await second).toBe(true);
  });

  it("gets a token first, then posts the signup in the body only", async () => {
    answer(202);
    expect(await send(signup, box, onAsk)).toBe(true);
    expect(turnstile.render).toHaveBeenCalledWith(
      box,
      expect.objectContaining({ sitekey: "site-key", action: "waitlist", "response-field": false, "before-interactive-callback": onAsk }),
    );
    expect(turnstile.remove).toHaveBeenCalledWith("widget");
    const [address, init] = fetchMock.mock.calls[0]!;
    expect(address).toBe(url);
    expect(init).toMatchObject({ method: "POST", credentials: "omit", referrerPolicy: "no-referrer" });
    expect(JSON.parse(String(init?.body))).toEqual({ action: "join", turnstile_token: "bot-token", signup });
  });

  it.each([200, 400, 403, 429, 502])("doesn't take the answer %i for a saved signup", async (status) => {
    answer(status);
    expect(await send(signup, box, onAsk)).toBe(false);
  });

  it.each(["error-callback", "timeout-callback", "unsupported-callback"])("sends nothing after %s", async (name) => {
    turnstile.render.mockImplementation((_box, options) => {
      queueMicrotask(() => options[name]());
      return "widget";
    });
    await expect(send(signup, box, onAsk)).rejects.toThrow();
    expect(turnstile.remove).toHaveBeenCalledWith("widget");
    expect(fetchMock).not.toHaveBeenCalled();
  });
});

describe("following a link", () => {
  it("posts the token in the body, and works while the form is closed", async () => {
    answer(200);
    expect(await linkFollower({ VITE_WAITLIST_URL: url })("leave", token)).toBe("done");
    const [address, init] = fetchMock.mock.calls[0]!;
    expect(address).toBe(url);
    expect(JSON.parse(String(init?.body))).toEqual({ action: "leave", token });
  });

  it("tells a dead link from a failure", async () => {
    const follow = linkFollower(env);
    answer(410);
    expect(await follow("confirm", token)).toBe("dead");
    answer(429);
    expect(await follow("confirm", token)).toBe("failed");
    fetchMock.mockRejectedValue(new Error("offline"));
    expect(await follow("confirm", token)).toBe("failed");
    expect(await linkFollower({})("confirm", token)).toBe("failed");
  });

  it("reads only a whole token from the address", () => {
    expect(readLinkToken(`#${token}`)).toBe(token);
    for (const hash of ["", "#", "#abc", `#${token}0`, `#${token.toUpperCase()}`]) expect(readLinkToken(hash)).toBeNull();
  });
});
