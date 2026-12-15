import { render, screen, within } from "@testing-library/react";
import { App } from "./App";

describe("landing page", () => {
  it("leads with the welcome headline and says the app is coming soon", () => {
    render(<App year={2026} />);
    expect(screen.getByRole("heading", { level: 1, name: "Better dates come in pairs." })).toBeInTheDocument();
    expect(screen.getByText("Coming soon")).toBeInTheDocument();
    expect(screen.getByText("Coming soon to iPhone and Android.")).toBeInTheDocument();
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

  it("doesn't sell the color mixing", () => {
    render(<App year={2026} />);
    expect(screen.queryByText(/colou?r/i)).not.toBeInTheDocument();
  });

  it("shows the year in the footer", () => {
    render(<App year={2026} />);
    expect(screen.getByText("© 2026 Double Dat")).toBeInTheDocument();
  });
});
