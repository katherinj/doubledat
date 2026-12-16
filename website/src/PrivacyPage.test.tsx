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

  it("is readable without JavaScript and doesn't start analytics", () => {
    const html = prerenderPrivacy(privacyHtml, 2026);
    expect(html).toContain("How to opt out");
    expect(html).not.toContain("main.tsx");
  });
});
