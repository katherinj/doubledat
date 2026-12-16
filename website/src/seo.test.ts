import indexHtml from "../index.html?raw";
import robots from "../public/robots.txt?raw";
import sitemap from "../public/sitemap.xml?raw";
import { closing, footer, hero, promises, steps } from "./content";
import { prerender } from "./prerender";

const site = "https://doubledat.co/";
const parse = (html: string) => new DOMParser().parseFromString(html, "text/html");
const doc = parse(indexHtml);
const meta = (name: string) =>
  doc.querySelector(`meta[name="${name}"], meta[property="${name}"]`)?.getAttribute("content");
const publicFiles = Object.keys(import.meta.glob("../public/*", { query: "?url" }));

describe("search and share metadata", () => {
  it("has a title, a description and one canonical URL", () => {
    expect(doc.title).toBe("Double Dat: better dates come in pairs");
    expect(meta("description")).toContain("two friends at a time");
    expect(doc.querySelector('link[rel="canonical"]')?.getAttribute("href")).toBe(site);
    expect(meta("og:url")).toBe(site);
  });

  it("gives link previews a large image with alt text", () => {
    expect(meta("og:title")).toBe(doc.title);
    expect(meta("og:description")).toBeTruthy();
    expect(meta("og:image")).toBe(`${site}share.png`);
    expect(meta("og:image:alt")).toContain("Better dates come in pairs.");
    expect(meta("twitter:card")).toBe("summary_large_image");
  });

  it("describes the site and organization, with no ratings, offers or launch date", () => {
    const data = JSON.parse(doc.querySelector('script[type="application/ld+json"]')?.textContent ?? "");
    expect(data["@graph"].map((item: { "@type": string }) => item["@type"])).toEqual(["Organization", "WebSite"]);
    expect(JSON.stringify(data)).not.toMatch(/rating|review|offers|datePublished/i);
  });

  it("only points to images and icons that exist", () => {
    const icons = [...doc.querySelectorAll('link[rel="icon"], link[rel="apple-touch-icon"]')].map((link) =>
      link.getAttribute("href"),
    );
    expect(icons).toHaveLength(3);
    for (const path of [...icons, "/share.png", "/icon-512.png"]) {
      expect(publicFiles).toContain(`../public${path}`);
    }
  });

  it("lets crawlers in and points them to the sitemap", () => {
    expect(robots).toContain("Allow: /");
    expect(robots).not.toContain("Disallow");
    expect(robots).toContain(`Sitemap: ${site}sitemap.xml`);
    expect(sitemap).toContain(`<loc>${site}</loc>`);
  });
});

describe("prerendered page", () => {
  it("has the page's text without running JavaScript", () => {
    const text = parse(prerender(indexHtml, 2026)).getElementById("root")?.textContent;
    const strings = [hero.subtitle, ...steps.items.map((step) => step.body), ...promises.items, closing.body];
    for (const string of [...strings, footer.copyright(2026)]) expect(text).toContain(string);
  });

  it("fails the build if index.html has nowhere to put the page", () => {
    expect(() => prerender("<html></html>", 2026)).toThrow();
  });
});
