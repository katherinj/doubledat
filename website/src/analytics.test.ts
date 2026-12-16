import { startAnalytics } from "./analytics";

type TagWindow = Window & { dataLayer?: ArrayLike<unknown>[] };
const tagWindow: TagWindow = window;
const googleScripts = () => document.querySelectorAll<HTMLScriptElement>('script[src*="google"]');
const commands = () => (tagWindow.dataLayer ?? []).map((command) => Array.from(command));

afterEach(() => {
  googleScripts().forEach((script) => script.remove());
  delete tagWindow.dataLayer;
});

describe("Google Analytics", () => {
  it.each([undefined, "", "  ", "UA-12345-1", "G-", "G-ABC&x=1"])("loads nothing when the ID is %j", (id) => {
    startAnalytics(id);
    expect(googleScripts()).toHaveLength(0);
    expect(tagWindow.dataLayer).toBeUndefined();
  });

  it("loads the Google tag once for a valid ID", () => {
    startAnalytics(" G-TEST123 ");
    expect([...googleScripts()].map((script) => script.src)).toEqual([
      "https://www.googletagmanager.com/gtm.js?id=G-TEST123",
    ]);
  });

  it("turns off advertising before anything is sent", () => {
    startAnalytics("G-TEST123");
    expect(commands()).toEqual([
      [
        "consent",
        "default",
        { ad_storage: "denied", ad_user_data: "denied", ad_personalization: "denied", analytics_storage: "granted" },
      ],
      ["set", "allow_google_signals", false],
      ["set", "allow_ad_personalization_signals", false],
      ["js", expect.any(Date)],
    ]);
  });

  it("queues commands in the form Google's tag reads", () => {
    startAnalytics("G-TEST123");
    expect(Object.prototype.toString.call(tagWindow.dataLayer?.[0])).toBe("[object Arguments]");
  });
});
