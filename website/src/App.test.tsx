import { fireEvent, render, screen, within } from "@testing-library/react";
import { App } from "./App";

describe("landing page", () => {
  it("leads with the headline and says when the app is coming", () => {
    render(<App year={2026} />);
    expect(screen.getByRole("heading", { level: 1, name: "Connections come in pairs." })).toBeInTheDocument();
    expect(screen.getByText("Coming February 2027")).toBeInTheDocument();
    expect(screen.getByText(/Coming to iPhone and Android in February 2027/)).toBeInTheDocument();
  });

  it("explains the three steps in order", () => {
    render(<App year={2026} />);
    const steps = within(screen.getByRole("region", { name: "How it works" }));
    expect(steps.getAllByRole("heading", { level: 3 }).map((h) => h.textContent)).toEqual([
      "Grab a friend.",
      "Like as a team.",
      "Meet as four.",
    ]);
  });

  it("lists what every pair of friends can count on", () => {
    render(<App year={2026} />);
    const section = screen.getByRole("region", { name: "Any pair of friends. No third wheels." });
    expect(within(section).getAllByRole("listitem")).toHaveLength(5);
  });

  it("answers common questions", () => {
    render(<App year={2026} />);
    const section = within(screen.getByRole("region", { name: "Good questions" }));
    expect(section.getAllByRole("heading", { level: 3 }).map((h) => h.textContent)).toEqual([
      "What is a double dating app?",
      "Do we have to be a couple?",
      "Can we just hang out as friends?",
      "Where and when is Double Dat launching?",
    ]);
  });

  it("shows Michelle and Kat in the phone", () => {
    render(<App year={2026} />);
    expect(screen.getByRole("img", { name: /Michelle and Kat/ })).toHaveTextContent("Michelle & Kat");
  });

  it("shows only pass and like in the phone", () => {
    const { container } = render(<App year={2026} />);
    expect(container.querySelectorAll(".phone-actions .round")).toHaveLength(2);
    expect(screen.getByRole("img", { name: /Michelle and Kat/ })).not.toHaveAccessibleName(/save/i);
  });

  it("picks one of the bios at random on each load", () => {
    const random = vi.spyOn(Math, "random");
    for (const [value, bio] of [
      [0, "The groupchat needs new characters"],
      [0.5, "Dating for the plot staying for the lore"],
      [0.99, "Currently accepting double date applications"],
    ] as const) {
      random.mockReturnValue(value);
      const { unmount } = render(<App year={2026} />);
      expect(screen.getByRole("img", { name: /Michelle and Kat/ })).toHaveTextContent(bio);
      unmount();
    }
    random.mockRestore();
  });

  it("offers to share under both waitlist forms", () => {
    render(<App year={2026} />);
    expect(screen.getAllByRole("button", { name: "Save my spot" })).toHaveLength(2);
    expect(screen.getAllByRole("button", { name: "Send to your bestie" })).toHaveLength(2);
  });

  it("links the menu to sections that exist", () => {
    const { container } = render(<App year={2026} />);
    const targets = [...container.querySelectorAll('header a[href^="#"]')].map((link) => link.getAttribute("href"));
    expect(targets).toHaveLength(4);
    for (const target of targets) expect(container.querySelector(String(target))).toBeInTheDocument();
  });

  it("says the waitlist isn't open instead of pretending to save an email", () => {
    render(<App year={2026} />);
    const hero = within(screen.getByRole("region", { name: "Connections come in pairs." }));
    const email = hero.getByRole("textbox", { name: "Your email" });
    fireEvent.change(email, { target: { value: "friend@example.com" } });
    expect(screen.queryByText(/we didn't save your email/)).not.toBeInTheDocument();
    fireEvent.submit(email);
    expect(screen.getByText(/we didn't save your email/)).toBeInTheDocument();
  });

  it("can't put a typed email in the URL if the form is sent before the page loads", () => {
    render(<App year={2026} />);
    for (const email of screen.getAllByRole("textbox")) expect(email).not.toHaveAttribute("name");
  });

  it("links to our Instagram", () => {
    render(<App year={2026} />);
    expect(screen.getByRole("link", { name: "Instagram" })).toHaveAttribute(
      "href",
      "https://www.instagram.com/doubledatco/",
    );
  });

  it("shows the year in the footer", () => {
    render(<App year={2026} />);
    expect(screen.getByText(/© 2026 Double Dat/)).toBeInTheDocument();
  });
});
