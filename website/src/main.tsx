import "./styles";

import { StrictMode } from "react";
import { createRoot, hydrateRoot } from "react-dom/client";
import { App } from "./App";
import { startAnalytics } from "./analytics";
import { showHomeAddress } from "./home-address";
import { TroubleBoundary } from "./TroublePage";

showHomeAddress();

const root = document.getElementById("root");
if (!root) throw new Error("missing #root");

const year = new Date().getFullYear();
const page = (
  <StrictMode>
    <TroubleBoundary year={year}>
      <App year={year} />
    </TroubleBoundary>
  </StrictMode>
);

// Reuse the prerendered HTML, unless the footer year has changed since the build (or this is the dev server).
if (root.dataset.year === String(year)) {
  hydrateRoot(root, page);
} else {
  createRoot(root).render(page);
}

startAnalytics(import.meta.env.VITE_GA_MEASUREMENT_ID);
