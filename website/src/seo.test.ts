import notFoundHtml from "../404.html?raw";
import indexHtml from "../index.html?raw";
import privacyHtml from "../privacy/index.html?raw";
import robots from "../public/robots.txt?raw";
import manifest from "../public/site.webmanifest?raw";
import sitemap from "../public/sitemap.xml?raw";
import cookiesHtml from "../cookies/index.html?raw";
import termsHtml from "../terms/index.html?raw";
import confirmHtml from "../waitlist/confirm/index.html?raw";
import leaveHtml from "../waitlist/leave/index.html?raw";
import { closing, faq, footer, hero, promises, steps } from "./content";
import { prerender } from "./prerender";

const site = "https://doubledat.co/";
const pages = {
  home: indexHtml,
  privacy: privacyHtml,
  terms: termsHtml,
  cookies: cookiesHtml,
  confirm: confirmHtml,
  leave: leaveHtml,
  "404": notFoundHtml,
};
const parse = (html: string) => new DOMParser().parseFromString(html, "text/html");
const doc = parse(indexHtml);
const meta = (name: string) =>
  doc.querySelector(`meta[name="${name}"], meta[property="${name}"]`)?.getAttribute("content");
const publicFiles = Object.keys(import.meta.glob("../public/*", { query: "?url" }));

describe("search and share metadata", () => {
  it("has a title, a description and one canonical URL", () => {
    expect(doc.title).toBe("Double Dat: the double date app for you and a friend");
    expect(meta("description")).toContain("double dating app");
    expect(meta("description")).toContain("New York, New Jersey and Pennsylvania");
    expect(doc.querySelector('link[rel="canonical"]')?.getAttribute("href")).toBe(site);
    expect(meta("og:url")).toBe(site);
  });

  it("gives link previews a large image with alt text", () => {
    expect(meta("og:title")).toBe(doc.title);
    expect(meta("og:description")).toBeTruthy();
    expect(meta("og:image")).toBe(`${site}share.png`);
    expect(meta("og:image:alt")).toContain("Connections come in pairs.");
    expect(meta("twitter:card")).toBe("summary_large_image");
  });

  it("describes the site and organization, with no ratings, offers or launch date", () => {
    const data = JSON.parse(doc.querySelector('script[type="application/ld+json"]')?.textContent ?? "");
    expect(data["@graph"].map((item: { "@type": string }) => item["@type"])).toEqual(["Organization", "WebSite"]);
    expect(data["@graph"][0].sameAs).toEqual(footer.socials.map((link) => link.href));
    expect(JSON.stringify(data)).not.toMatch(/rating|review|offers|datePublished/i);
  });

  it.each(Object.entries(pages))("uses the same icons on the %s page, and each file exists", (_, html) => {
    const head = parse(html).head;
    const links = [...head.querySelectorAll('link[rel="icon"], link[rel="apple-touch-icon"], link[rel="manifest"]')];
    const paths = links.map((link) => link.getAttribute("href"));
    expect(paths).toEqual([
      "/favicon.svg",
      "/favicon.ico",
      "/favicon-32x32.png",
      "/favicon-16x16.png",
      "/apple-touch-icon.png",
      "/site.webmanifest",
    ]);
    for (const path of [...paths, "/share.png", "/icon-512.png"]) expect(publicFiles).toContain(`../public${path}`);
    const themeColors = [...head.querySelectorAll('meta[name="theme-color"]')].map((tag) => tag.getAttribute("content"));
    expect(themeColors).toEqual(["#2F6BFF"]);
  });

  it("has a web manifest whose icons exist", () => {
    const data = JSON.parse(manifest);
    expect(data).toMatchObject({
      name: "Double Dat",
      short_name: "Double Dat",
      start_url: "/",
      display: "standalone",
      theme_color: "#2F6BFF",
      background_color: "#2F6BFF",
    });
    expect(data.icons).toEqual([
      { src: "/icon-192.png", sizes: "192x192", type: "image/png" },
      { src: "/icon-512.png", sizes: "512x512", type: "image/png", purpose: "any maskable" },
    ]);
    for (const { src } of data.icons) expect(publicFiles).toContain(`../public${src}`);
  });

  it("lets crawlers in and points them to the sitemap", () => {
    expect(robots).toContain("Allow: /");
    expect(robots).not.toContain("Disallow");
    expect(robots).toContain(`Sitemap: ${site}sitemap.xml`);
    expect(sitemap).toContain(`<loc>${site}</loc>`);
  });
});

describe("confirm and leave pages", () => {
  it.each([confirmHtml, leaveHtml])("stay out of search, and tell no other site where you came from", (html) => {
    expect(html).toContain('<meta name="robots" content="noindex" />');
    expect(html).toContain('<meta name="referrer" content="no-referrer" />');
    expect(sitemap).not.toContain("/waitlist/");
  });
});

describe("prerendered page", () => {
  it("has the page's text without running JavaScript", () => {
    const text = parse(prerender(indexHtml, 2026)).getElementById("root")?.textContent;
    const strings = [hero.subtitle, ...steps.items.map((step) => step.body), ...promises.items, closing.body];
    const questions = faq.items.flatMap((item) => [item.question, item.answer]);
    for (const string of [...strings, ...questions, footer.copyright(2026)]) expect(text).toContain(string);
  });

  it("says in visible text that this is a double dating app", () => {
    const page = parse(prerender(indexHtml, 2026));
    expect(page.querySelector(".hero-subtitle")?.textContent).toContain("double dating app");
    expect(page.querySelector("#faq")?.textContent).toContain("go on a double date");
  });

  it("fails the build if index.html has nowhere to put the page", () => {
    expect(() => prerender("<html></html>", 2026)).toThrow();
  });
});
