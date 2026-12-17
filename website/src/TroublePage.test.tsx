import { render, screen } from "@testing-library/react";
import troubleHtml from "../404.html?raw";
import { prerenderTrouble } from "./prerender";
import { TroubleBoundary, TroublePage } from "./TroublePage";

const heading = () => screen.queryByRole("heading", { level: 1, name: /Technical\s+difficulties/ });

describe("trouble page", () => {
  it("says what happened and offers a retry and a way home", () => {
    render(<TroublePage year={2026} />);
    expect(heading()).toBeInTheDocument();
    expect(screen.getByText(/try again later/)).toBeInTheDocument();
    expect(screen.getByText("Try again").closest("a")).toHaveAttribute("href", "");
    expect(screen.getByRole("link", { name: "Go to the home page" })).toHaveAttribute("href", "/");
  });

  it("replaces a page that crashes", () => {
    const quiet = vi.spyOn(console, "error").mockImplementation(() => {});
    const Crash = () => {
      throw new Error("boom");
    };
    render(
      <TroubleBoundary year={2026}>
        <Crash />
      </TroubleBoundary>,
    );
    expect(heading()).toBeInTheDocument();
    expect(screen.queryByText(/boom/)).not.toBeInTheDocument();
    quiet.mockRestore();
  });

  it("stays out of the way when the page works", () => {
    render(<TroubleBoundary year={2026}>All good</TroubleBoundary>);
    expect(screen.getByText("All good")).toBeInTheDocument();
    expect(heading()).not.toBeInTheDocument();
  });

  it("has a backup 404 file that works without JavaScript and stays out of search", () => {
    const html = prerenderTrouble(troubleHtml, 2026);
    expect(html).toContain("Please try again later.");
    expect(html).toContain('content="noindex"');
    expect(html).not.toContain("main.tsx");
  });
});
