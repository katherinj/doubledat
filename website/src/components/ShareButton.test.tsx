import { fireEvent, render, screen } from "@testing-library/react";
import { ShareButton } from "./ShareButton";

const set = (name: "share" | "clipboard", value: unknown) =>
  Object.defineProperty(navigator, name, { value, configurable: true });

describe("send to your bestie", () => {
  afterEach(() => {
    set("share", undefined);
    set("clipboard", undefined);
  });

  it("opens the share sheet with the invite", async () => {
    const share = vi.fn().mockResolvedValue(undefined);
    set("share", share);
    render(<ShareButton color="yellow" />);
    fireEvent.click(screen.getByRole("button", { name: "Send to your bestie" }));
    await vi.waitFor(() => expect(share).toHaveBeenCalledOnce());
    expect(share).toHaveBeenCalledWith({
      title: "Double Dat",
      text: "Be my plus one on Double Dat? Join the waitlist with me.",
      url: "https://doubledat.co",
    });
  });

  it("copies the text and link where there is no share sheet", async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    set("clipboard", { writeText });
    render(<ShareButton color="blue" />);
    fireEvent.click(screen.getByRole("button"));
    expect(await screen.findByRole("button", { name: "Link copied!" })).toBeInTheDocument();
    expect(writeText).toHaveBeenCalledWith(
      "Be my plus one on Double Dat? Join the waitlist with me. https://doubledat.co",
    );
  });

  it("does nothing when someone closes the share sheet", async () => {
    const writeText = vi.fn();
    set("share", vi.fn().mockRejectedValue(new DOMException("closed", "AbortError")));
    set("clipboard", { writeText });
    render(<ShareButton color="yellow" />);
    fireEvent.click(screen.getByRole("button"));
    await new Promise((done) => setTimeout(done));
    expect(writeText).not.toHaveBeenCalled();
    expect(screen.getByRole("button", { name: "Send to your bestie" })).toBeInTheDocument();
  });

  it("shows the address when it can't copy either", async () => {
    render(<ShareButton color="yellow" />);
    fireEvent.click(screen.getByRole("button"));
    expect(await screen.findByText("Send them to doubledat.co")).toBeInTheDocument();
  });
});
