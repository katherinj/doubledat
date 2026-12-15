/// <reference types="vitest/config" />
import react from "@vitejs/plugin-react";
import { defineConfig, type Plugin, runnerImport } from "vite";

/** Writes the page's HTML into the built index.html. Build only: the dev server renders in the browser. */
const prerenderPage: Plugin = {
  name: "prerender-page",
  apply: "build",
  async transformIndexHtml(html) {
    const { module } = await runnerImport<typeof import("./src/prerender")>("./src/prerender.tsx");
    return module.prerender(html);
  },
};

export default defineConfig({
  plugins: [react(), prerenderPage],
  test: {
    environment: "jsdom",
    globals: true,
    setupFiles: ["./src/test-setup.ts"],
  },
});
