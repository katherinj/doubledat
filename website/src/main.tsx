import "@fontsource/fredoka/500.css";
import "@fontsource/fredoka/600.css";
import "@fontsource/fredoka/700.css";
import "@fontsource/nunito/400.css";
import "@fontsource/nunito/600.css";
import "@fontsource/nunito/700.css";
import "./styles/tokens.css";
import "./styles/global.css";

import { StrictMode } from "react";
import { createRoot, hydrateRoot } from "react-dom/client";
import { App } from "./App";
import { startAnalytics } from "./analytics";

const root = document.getElementById("root");
if (!root) throw new Error("missing #root");

const year = new Date().getFullYear();
const page = (
  <StrictMode>
    <App year={year} />
  </StrictMode>
);

// Reuse the prerendered HTML, unless the footer year has changed since the build (or this is the dev server).
if (root.dataset.year === String(year)) {
  hydrateRoot(root, page);
} else {
  createRoot(root).render(page);
}

startAnalytics(import.meta.env.VITE_GA_MEASUREMENT_ID);
