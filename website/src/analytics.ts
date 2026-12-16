type TagWindow = Window & { dataLayer?: unknown[] };

const measurementId = /^G-[A-Z0-9]+$/;

/**
 * Loads Google Analytics 4. Does nothing without a valid Measurement ID, so local runs, tests and CI never
 * contact Google. The ID comes from VITE_GA_MEASUREMENT_ID at build time.
 */
export function startAnalytics(id: string | undefined): void {
  const tagId = id?.trim();
  if (!tagId || !measurementId.test(tagId)) return;

  const tagWindow: TagWindow = window;
  const dataLayer = (tagWindow.dataLayer ??= []);
  // Google's tag only reads commands pushed as an `arguments` object, not as an array.
  function gtag(..._command: unknown[]) {
    dataLayer.push(arguments);
  }

  // Page counts only: no advertising storage, ad personalization or Google signals. Must run before the tag loads.
  gtag("consent", "default", {
    ad_storage: "denied",
    ad_user_data: "denied",
    ad_personalization: "denied",
    analytics_storage: "granted",
  });
  gtag("set", "allow_google_signals", false);
  gtag("set", "allow_ad_personalization_signals", false);
  gtag("js", new Date());

  const script = document.createElement("script");
  script.async = true;
  script.src = `https://www.googletagmanager.com/gtm.js?id=${tagId}`;
  document.head.append(script);
}
