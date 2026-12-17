interface ImportMetaEnv {
  readonly VITE_GA_MEASUREMENT_ID?: string;
  /** The waitlist Edge Function's address. Makes confirm and leave links work. */
  readonly VITE_WAITLIST_URL?: string;
  /** Turnstile's public site key. With VITE_WAITLIST_URL, opens the waitlist form. */
  readonly VITE_TURNSTILE_SITE_KEY?: string;
}
