// The confirm and leave pages. No analytics here: their addresses hold a private token.
import "./styles";

import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { LinkPage } from "./LinkPage";
import { linkFollower, readLinkToken } from "./waitlist-api";

const root = document.getElementById("root");
if (!root) throw new Error("missing #root");

const { pathname, hash } = window.location;
const token = readLinkToken(hash);
// Keep the token out of the browser's history and of screenshots or copies of the address.
if (hash) window.history.replaceState(null, "", pathname);

createRoot(root).render(
  <StrictMode>
    <LinkPage
      action={pathname.startsWith("/waitlist/leave") ? "leave" : "confirm"}
      token={token}
      follow={linkFollower(import.meta.env)}
      year={new Date().getFullYear()}
    />
  </StrictMode>,
);
