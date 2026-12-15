import { StrictMode } from "react";
import { renderToString } from "react-dom/server";
import { App } from "./App";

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
