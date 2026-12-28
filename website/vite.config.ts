/// <reference types="vitest/config" />
import react from "@vitejs/plugin-react";
import { defineConfig, type Plugin, runnerImport } from "vite";

let env: Record<string, string> = {};

/** Writes each page's HTML into its index.html. On the dev server, the landing page renders in the browser instead. */
const prerenderPages: Plugin = {
  name: "prerender-pages",
  configResolved(config) {
    env = config.env;
  },
  async transformIndexHtml(html, { path, server }) {
    // Confirm and leave pages render in the browser: they do nothing without it.
    if (path.startsWith("/waitlist/")) return html;
    const isPrivacy = path.startsWith("/privacy/");
    const isTerms = path.startsWith("/terms/");
    const isCookies = path.startsWith("/cookies/");
    const isTrouble = path === "/404.html";
    if (server && !isPrivacy && !isTerms && !isCookies && !isTrouble) return html;
    const { module } = await runnerImport<typeof import("./src/prerender")>("./src/prerender.tsx");
    if (isTrouble) return module.prerenderTrouble(html);
    if (isTerms || isCookies) return module.prerenderLegal(html, isTerms ? "terms" : "cookies");
    return isPrivacy ? module.prerenderPrivacy(html, module.isWaitlistOpen(env)) : module.prerender(html);
  },
};

export default defineConfig({
  plugins: [react(), prerenderPages],
  build: {
    rolldownOptions: {
      input: [
        "index.html",
        "privacy/index.html",
        "terms/index.html",
        "cookies/index.html",
        "waitlist/confirm/index.html",
        "waitlist/leave/index.html",
        "404.html",
      ],
    },
  },
  test: {
    environment: "jsdom",
    globals: true,
    setupFiles: ["./src/test-setup.ts"],
    // Vitest replaces CSS with an empty string unless told otherwise; tests read this file's rules.
    css: { include: [/global\.css/] },
  },
});
