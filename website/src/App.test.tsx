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
    expect(screen.getAllByRole("button", { name: "Next" })).toHaveLength(2);
    expect(screen.getAllByRole("button", { name: "Send to your bestie" })).toHaveLength(2);
  });

  it("links the menu to sections that exist", () => {
    const { container } = render(<App year={2026} />);
    const targets = [...container.querySelectorAll('header a[href^="#"]')].map((link) => link.getAttribute("href"));
    expect(targets).toHaveLength(4);
    for (const target of targets) expect(container.querySelector(String(target))).toBeInTheDocument();
  });

  it("takes the header button to the closing form's first field", () => {
    const scrollIntoView = vi.fn();
    Element.prototype.scrollIntoView = scrollIntoView;
    render(<App year={2026} />);
    const closing = within(screen.getByRole("region", { name: "See you two soon." }));
    fireEvent.click(screen.getByRole("link", { name: "Join the waitlist" }));
    expect(scrollIntoView).toHaveBeenCalledOnce();
    expect(closing.getByRole("textbox", { name: "Email" })).toHaveFocus();
  });

  it("keeps the two waitlist forms apart", () => {
    const { container } = render(<App year={2026} />);
    const hero = within(screen.getByRole("region", { name: "Connections come in pairs." }));
    const closing = within(screen.getByRole("region", { name: "See you two soon." }));
    for (const [form, email] of [[hero, "one@example.test"], [closing, "two@example.test"]] as const) {
      fireEvent.change(form.getByRole("textbox", { name: "Email" }), { target: { value: email } });
      fireEvent.click(form.getByRole("button", { name: "Next" }));
    }
    expect(hero.getByText("one@example.test")).toBeInTheDocument();
    expect(closing.getByText("two@example.test")).toBeInTheDocument();

    fireEvent.click(hero.getByRole("button", { name: "Save my spot" }));
    expect(hero.getByRole("combobox", { name: "State" })).toBeInvalid();
    expect(closing.getByRole("combobox", { name: "State" })).not.toHaveAttribute("aria-invalid");

    const ids = [...container.querySelectorAll("[id]")].map((element) => element.id);
    expect(new Set(ids).size).toBe(ids.length);
  });

  it("can't put a typed email in the URL if the form is sent before the page loads", () => {
    render(<App year={2026} />);
    for (const email of screen.getAllByRole("textbox")) expect(email).not.toHaveAttribute("name");
  });

  it.each([
    ["Instagram", "https://www.instagram.com/doubledatco/"],
    ["Facebook", "https://www.facebook.com/profile.php?id=61597789678327"],
    ["Threads", "https://www.threads.com/@doubledatco"],
    ["TikTok", "https://www.tiktok.com/@doubledatco"],
  ])("links to the official %s profile", (name, href) => {
    render(<App year={2026} />);
    expect(screen.getByRole("link", { name })).toHaveAttribute("href", href);
  });

  it("shows the year in the footer", () => {
    render(<App year={2026} />);
    expect(screen.getByText(/© 2026 Double Dat/)).toBeInTheDocument();
  });
});
