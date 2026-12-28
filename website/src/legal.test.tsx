import { render, screen } from "@testing-library/react";
import cookiesHtml from "../cookies/index.html?raw";
import sitemap from "../public/sitemap.xml?raw";
import termsHtml from "../terms/index.html?raw";
import { App } from "./App";
import { cookies, terms } from "./legal";
import { prerenderLegal } from "./prerender";

const pages = [
  { page: "terms", label: "Terms", source: termsHtml, text: terms },
  { page: "cookies", label: "Cookies", source: cookiesHtml, text: cookies },
] as const;

describe.each(pages)("$page page", ({ page, label, source, text }) => {
  const html = prerenderLegal(source, page, 2026);
  const doc = new DOMParser().parseFromString(html, "text/html");

  it("is linked from the landing page and listed in the sitemap", () => {
    render(<App year={2026} />);
    expect(screen.getByRole("link", { name: label })).toHaveAttribute("href", `/${page}/`);
    expect(sitemap).toContain(`<loc>https://doubledat.co/${page}/</loc>`);
    expect(doc.querySelector('link[rel="canonical"]')?.getAttribute("href")).toBe(`https://doubledat.co/${page}/`);
  });

  it("is readable without JavaScript and doesn't start analytics", () => {
    expect(doc.querySelector("h1")?.textContent).toBe(text.title);
    for (const section of text.sections) {
      for (const paragraph of section.body) expect(doc.body.textContent).toContain(paragraph);
    }
    expect(html).not.toContain("main.tsx");
  });

  it("gives a date and an email address for questions", () => {
    expect(doc.body.textContent).toContain("Last updated December 27, 2026");
    expect(doc.querySelector('main a[href="mailto:privacy@doubledat.co"]')).not.toBeNull();
  });
});

it("names the analytics cookies and how to opt out", () => {
  const html = prerenderLegal(cookiesHtml, "cookies", 2026);
  expect(html).toContain("two cookies, _ga and one starting with _ga_");
  expect(html).toContain("https://tools.google.com/dlpage/gaoptout");
});
