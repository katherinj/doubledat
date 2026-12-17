import { render, screen } from "@testing-library/react";
import { Sticker } from "./Sticker";

const layer = (root: ParentNode, name: string) =>
  [...root.querySelectorAll(`.sticker-${name} path`)].map((path) => path.getAttribute("d") ?? "");
const shapes = (path = "") => path.split("Z").length - 1;

describe("sticker lettering", () => {
  it("reads as plain text, not as a picture", () => {
    render(
      <h2>
        <Sticker lines={["Any pair", "of friends."]} />
      </h2>,
    );
    expect(screen.getByRole("heading", { name: "Any pair of friends." })).toBeInTheDocument();
  });

  it("fills letter holes with the edge color", () => {
    const { container } = render(<Sticker lines={["o"]} />);
    expect(shapes(layer(container, "letters")[0])).toBe(2);
    expect(shapes(layer(container, "edge")[0])).toBe(1);
    expect(shapes(layer(container, "shadow")[0])).toBe(1);
  });

  it("closes the gap in the middle of a C", () => {
    const { container } = render(<Sticker lines={["C"]} />);
    expect(shapes(layer(container, "letters")[0])).toBe(1);
    expect(shapes(layer(container, "edge")[0])).toBe(2);
  });

  it("draws shapes, so the font can't be swapped", () => {
    const { container } = render(<Sticker lines={["double dat"]} />);
    expect(layer(container, "letters")).toHaveLength(9);
    expect(container.querySelector("text")).toBeNull();
  });

  it("stops the build when a letter has no outline", () => {
    vi.spyOn(console, "error").mockImplementation(() => {});
    expect(() => render(<Sticker lines={["é"]} />)).toThrow(/sticker_glyphs\.py/);
    vi.restoreAllMocks();
  });
});
