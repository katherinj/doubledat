import { StrictMode } from "react";
import { renderToStaticMarkup, renderToString } from "react-dom/server";
import { App } from "./App";
import { PrivacyPage } from "./PrivacyPage";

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

/** The privacy notice is plain HTML: no React in the browser and no analytics. */
export function prerenderPrivacy(html: string, year = new Date().getFullYear()): string {
  if (!html.includes(emptyRoot)) throw new Error(`privacy/index.html must contain ${emptyRoot}`);
  return html.replace(emptyRoot, () => `<div id="root">${renderToStaticMarkup(<PrivacyPage year={year} />)}</div>`);
}
