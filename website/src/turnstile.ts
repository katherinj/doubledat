// Start downloading on step two. Only a submission renders the widget and requests a token.
type TurnstileOptions = {
  sitekey: string;
  action: string;
  appearance: "interaction-only";
  size: "flexible";
  retry: "never";
  "response-field": false;
  callback: (token: string) => void;
  "error-callback": () => boolean;
  "timeout-callback": () => void;
  "unsupported-callback": () => void;
  "before-interactive-callback": () => void;
};

type Turnstile = {
  render: (container: HTMLElement, options: TurnstileOptions) => string;
  remove: (widgetId: string) => void;
};

type TurnstileWindow = Window & { turnstile?: Turnstile };

/** Cloudflare requires this exact address: the script can't be hosted here. */
export const turnstileScript = "https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit";

let loading: Promise<Turnstile> | undefined;

function loadTurnstile(): Promise<Turnstile> {
  loading ??= new Promise<Turnstile>((resolve, reject) => {
    const script = document.createElement("script");
    script.src = turnstileScript;
    script.onload = () => {
      const { turnstile } = window as TurnstileWindow;
      if (turnstile) resolve(turnstile);
      else reject(new Error("turnstile didn't start"));
    };
    script.onerror = () => {
      script.remove();
      reject(new Error("turnstile didn't load"));
    };
    document.head.append(script);
  }).catch((error: unknown) => {
    // Load it again on the next try.
    loading = undefined;
    throw error;
  });
  return loading;
}

export function preloadTurnstile(): void {
  // Best effort. A failed download clears the cache so submission can try again.
  void loadTurnstile().catch(() => undefined);
}

/**
 * A new single-use token. Shows Turnstile's box inside `container` only if the visitor has to do something, and then
 * calls `onAsk`.
 */
export async function getTurnstileToken(sitekey: string, container: HTMLElement, onAsk: () => void): Promise<string> {
  const turnstile = await loadTurnstile();
  let widgetId: string | undefined;
  try {
    return await new Promise<string>((resolve, reject) => {
      const fail = () => reject(new Error("turnstile check failed"));
      widgetId = turnstile.render(container, {
        sitekey,
        // The server accepts only tokens made for this action.
        action: "waitlist",
        appearance: "interaction-only",
        size: "flexible",
        retry: "never",
        "response-field": false,
        callback: resolve,
        "error-callback": () => {
          fail();
          return true;
        },
        "timeout-callback": fail,
        "unsupported-callback": fail,
        "before-interactive-callback": onAsk,
      });
    });
  } finally {
    if (widgetId !== undefined) turnstile.remove(widgetId);
  }
}
