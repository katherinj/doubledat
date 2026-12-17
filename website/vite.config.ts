/// <reference types="vitest/config" />
import react from "@vitejs/plugin-react";
import { defineConfig, type Plugin, runnerImport } from "vite";

/** Writes each page's HTML into its index.html. On the dev server, the landing page renders in the browser instead. */
const prerenderPages: Plugin = {
  name: "prerender-pages",
  async transformIndexHtml(html, { path, server }) {
    const isPrivacy = path.startsWith("/privacy/");
    const isTrouble = path === "/404.html";
    if (server && !isPrivacy && !isTrouble) return html;
    const { module } = await runnerImport<typeof import("./src/prerender")>("./src/prerender.tsx");
    if (isTrouble) return module.prerenderTrouble(html);
    return isPrivacy ? module.prerenderPrivacy(html) : module.prerender(html);
  },
};

export default defineConfig({
  plugins: [react(), prerenderPages],
  build: { rolldownOptions: { input: ["index.html", "privacy/index.html", "404.html"] } },
  test: {
    environment: "jsdom",
    globals: true,
    setupFiles: ["./src/test-setup.ts"],
  },
});
