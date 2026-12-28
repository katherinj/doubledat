import { StrictMode } from "react";
import { renderToStaticMarkup, renderToString } from "react-dom/server";
import { App } from "./App";
import { Notice } from "./components/Notice";
import { cookies, terms } from "./legal";
import { PrivacyPage } from "./PrivacyPage";
import { TroublePage } from "./TroublePage";

// For vite.config.ts.
export { isWaitlistOpen } from "./waitlist-api";

const emptyRoot = '<div id="root"></div>';

/** Puts the page's HTML inside #root at build time, so crawlers that don't run JavaScript can read it. */
export function prerender(html: string, year = new Date().getFullYear()): string {
  if (!html.includes(emptyRoot)) throw new Error(`index.html must contain ${emptyRoot}`);
  const page = renderToString(
    <StrictMode>
      <App year={year} />
    </StrictMode>,
  );
  return html.replace(emptyRoot, () => `<div id="root" data-year="${year}">${page}</div>`);
}

/** The privacy notice is plain HTML: no React in the browser and no analytics. It says whether the waitlist is open. */
export function prerenderPrivacy(html: string, waitlistOpen: boolean, year = new Date().getFullYear()): string {
  if (!html.includes(emptyRoot)) throw new Error(`privacy/index.html must contain ${emptyRoot}`);
  const page = renderToStaticMarkup(<PrivacyPage year={year} waitlistOpen={waitlistOpen} />);
  return html.replace(emptyRoot, () => `<div id="root">${page}</div>`);
}

const legalPages = { terms, cookies };

/** Terms and Cookies are plain HTML like the privacy notice. */
export function prerenderLegal(html: string, page: keyof typeof legalPages, year = new Date().getFullYear()): string {
  if (!html.includes(emptyRoot)) throw new Error(`${page}/index.html must contain ${emptyRoot}`);
  const markup = renderToStaticMarkup(<Notice text={legalPages[page]} year={year} />);
  return html.replace(emptyRoot, () => `<div id="root">${markup}</div>`);
}

/** 404.html is plain HTML too. It's a backup: unknown addresses normally get the home page (wrangler.jsonc). */
export function prerenderTrouble(html: string, year = new Date().getFullYear()): string {
  if (!html.includes(emptyRoot)) throw new Error(`404.html must contain ${emptyRoot}`);
  return html.replace(emptyRoot, () => `<div id="root">${renderToStaticMarkup(<TroublePage year={year} />)}</div>`);
}
