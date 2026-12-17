import { render, screen } from "@testing-library/react";
import privacyHtml from "../privacy/index.html?raw";
import sitemap from "../public/sitemap.xml?raw";
import { App } from "./App";
import { PrivacyPage } from "./PrivacyPage";
import { prerenderPrivacy } from "./prerender";

describe("privacy notice", () => {
  it("is linked from the landing page and listed in the sitemap", () => {
    render(<App year={2026} />);
    expect(screen.getByRole("link", { name: "Privacy" })).toHaveAttribute("href", "/privacy/");
    expect(sitemap).toContain("<loc>https://doubledat.co/privacy/</loc>");
  });

  it("discloses Google Analytics, its cookies and how to opt out", () => {
    render(<PrivacyPage year={2026} />);
    expect(screen.getByRole("heading", { level: 1, name: "Privacy notice" })).toBeInTheDocument();
    expect(screen.getByText(/We use Google Analytics.*scroll to the end, links you follow/)).toBeInTheDocument();
    expect(screen.getByText(/sets two cookies, _ga/)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /How Google uses information/ })).toHaveAttribute(
      "href",
      "https://policies.google.com/technologies/partner-sites",
    );
    expect(screen.getByRole("link", { name: /opt-out add-on/ })).toBeInTheDocument();
  });

  it("gives an email address for questions", () => {
    render(<PrivacyPage year={2026} />);
    expect(screen.getByRole("link", { name: "privacy@doubledat.co" })).toHaveAttribute(
      "href",
      "mailto:privacy@doubledat.co",
    );
  });

  it("says the waitlist is closed until a build opens it", () => {
    const closed = prerenderPrivacy(privacyHtml, false, 2026);
    expect(closed).toContain("The waitlist isn&#x27;t open yet");
    expect(closed).toContain("Last updated December 16, 2026");

    const open = prerenderPrivacy(privacyHtml, true, 2026);
    expect(open).not.toContain("isn&#x27;t open yet");
    for (const text of ["How to leave the waitlist", "Supabase", "Postmark", "Cloudflare Turnstile", "after 14 days"]) {
      expect(open).toContain(text);
    }
    // Still says everything about analytics.
    for (const text of ["We use Google Analytics", "two cookies, _ga", "opt-out add-on", "14 months"]) {
      expect(open).toContain(text);
    }
  });

  it("is readable without JavaScript and doesn't start analytics", () => {
    const html = prerenderPrivacy(privacyHtml, false, 2026);
    expect(html).toContain("How to opt out");
    expect(html).not.toContain("main.tsx");
  });
});
