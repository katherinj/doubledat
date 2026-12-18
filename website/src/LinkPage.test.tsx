import { StrictMode } from "react";
import { act, fireEvent, render, screen } from "@testing-library/react";
import { links, share } from "./content";
import { LinkPage } from "./LinkPage";
import css from "./styles/global.css?raw";
import type { LinkAction, LinkResult } from "./waitlist-api";

const token = "ab".repeat(32);

function open(action: LinkAction, result: LinkResult | Promise<LinkResult> = "done", given: string | null = token) {
  const follow = vi.fn(async () => result);
  render(
    <StrictMode>
      <LinkPage action={action} token={given} follow={follow} year={2026} />
    </StrictMode>,
  );
  return follow;
}
const heading = () => screen.getByRole("heading", { level: 1 }).textContent;
const button = (action: LinkAction) => screen.queryByRole("button", { name: links[action].button });

describe("confirm page", () => {
  it("submits once in Strict Mode and shares only the public invitation after success", async () => {
    let resolve: (result: LinkResult) => void;
    const promise = new Promise<LinkResult>((finish) => (resolve = finish));
    const follow = open("confirm", promise);
    expect(follow).toHaveBeenCalledExactlyOnceWith("confirm", token);
    expect(screen.getByText(links.confirm.body)).toBeInTheDocument();
    expect(screen.queryByText(links.confirm.done.body)).not.toBeInTheDocument();
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
    await act(async () => resolve("done"));
    expect(screen.getByText(links.confirm.done.body).parentElement).toHaveFocus();
    expect(screen.getByRole("link", { name: links.home })).toHaveAttribute("href", "/");
    const send = vi.fn().mockResolvedValue(undefined);
    const original = Object.getOwnPropertyDescriptor(navigator, "share");
    Object.defineProperty(navigator, "share", { value: send, configurable: true });
    try {
      fireEvent.click(screen.getByRole("button", { name: share.button }));
      expect(send).toHaveBeenCalledExactlyOnceWith({
        title: share.title,
        text: share.text,
        url: "https://doubledat.co",
      });
    } finally {
      if (original) Object.defineProperty(navigator, "share", original);
      else Reflect.deleteProperty(navigator, "share");
    }
  });

  it("only retries a failed confirmation when requested", async () => {
    const follow = open("confirm", "failed");
    const retry = await screen.findByRole("button", { name: "Try again" });
    expect(follow).toHaveBeenCalledOnce();
    expect(screen.queryByText(share.button)).not.toBeInTheDocument();
    follow.mockResolvedValueOnce("done");
    fireEvent.click(retry);
    expect(await screen.findByText(links.confirm.done.body)).toBeInTheDocument();
    expect(follow).toHaveBeenCalledTimes(2);
  });

  it("explains a failed confirmation without pointing to the privacy address", async () => {
    open("confirm", "failed");
    expect(await screen.findByText(links.confirm.failed)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: links.home })).toHaveClass("button-cream");
    expect(heading()).toBe(links.confirm.failedTitle.join(" "));
    expect(screen.queryByText(/privacy@/)).not.toBeInTheDocument();
  });

  it("keeps the Try again button, its focus and the heading while retrying", async () => {
    let finish = (_result: LinkResult) => {};
    const follow = open("confirm", "failed");
    const retry = await screen.findByRole("button", { name: "Try again" });
    retry.focus();
    follow.mockReturnValueOnce(new Promise<LinkResult>((resolve) => (finish = resolve)));
    fireEvent.click(retry);
    expect(retry).toBeInTheDocument();
    expect(retry).toHaveFocus();
    expect(retry).toHaveAttribute("aria-disabled", "true");
    expect(heading()).toBe(links.confirm.failedTitle.join(" "));
    expect(screen.getByRole("status")).toHaveTextContent(links.sending);
    fireEvent.click(retry);
    expect(follow).toHaveBeenCalledTimes(2);
    await act(async () => finish("failed"));
    expect(retry).toHaveFocus();
    expect(retry).not.toHaveAttribute("aria-disabled", "true");
    expect(screen.getByRole("status")).toHaveTextContent(links.confirm.stillFailed);
  });

  it("makes sharing the main action after success, with the home link secondary", async () => {
    open("confirm");
    const send = await screen.findByRole("button", { name: share.button });
    const home = screen.getByRole("link", { name: links.home });
    expect(send.parentElement).toBe(home.parentElement);
    expect(send.compareDocumentPosition(home) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(send).toHaveClass("button-yellow");
    expect(home).toHaveClass("button-cream");
    expect(home).not.toHaveClass("button-yellow");
  });

  it("shows an expired link without sharing", async () => {
    open("confirm", "dead");
    expect(await screen.findByText(links.confirm.dead)).toBeInTheDocument();
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
  });

  it("never submits a missing token", () => {
    expect(open("confirm", "done", null)).not.toHaveBeenCalled();
    expect(screen.getByText(links.missing)).toBeInTheDocument();
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
  });
});

describe("leave page", () => {
  const action = "leave";
  it("does nothing until the button is pressed, because mail scanners open links", async () => {
    const follow = open(action);
    expect(screen.getByText(links[action].body)).toBeInTheDocument();
    expect(follow).not.toHaveBeenCalled();

    await act(async () => fireEvent.click(button(action)!));
    expect(follow).toHaveBeenCalledExactlyOnceWith(action, token);
    expect(heading()).toBe(links[action].done.title.join(" "));
    expect(screen.getByText(links[action].done.body).parentElement).toHaveFocus();
    expect(button(action)).not.toBeInTheDocument();
    expect(screen.queryByText(share.button)).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: links.home })).toHaveAttribute("href", "/");
  });

  it("explains a dead link", async () => {
    open(action, "dead");
    await act(async () => fireEvent.click(button(action)!));
    expect(heading()).toBe("This link isn’t working.");
    expect(screen.getByText(links[action].dead).parentElement).toHaveFocus();
  });

  it("can be tried again after a failure", async () => {
    const follow = open(action, "failed");
    await act(async () => fireEvent.click(button(action)!));
    expect(screen.getByRole("status")).toHaveTextContent(links.failed);
    await act(async () => fireEvent.click(button(action)!));
    expect(follow).toHaveBeenCalledTimes(2);
  });

  it("sends once when pressed twice", async () => {
    let finish = (_result: LinkResult) => {};
    const follow = open(action, new Promise<LinkResult>((resolve) => (finish = resolve)));
    fireEvent.click(button(action)!);
    fireEvent.click(button(action)!);
    expect(button(action)).toHaveAttribute("aria-disabled", "true");
    expect(follow).toHaveBeenCalledOnce();
    await act(async () => finish("done"));
  });

  it("offers a way home without leaving", () => {
    const follow = open(action);
    expect(screen.getByRole("link", { name: links.home })).toHaveAttribute("href", "/");
    expect(screen.getByRole("link", { name: links.home })).toHaveClass("button-cream");
    expect(follow).not.toHaveBeenCalled();
  });

  it("shows loading dots in the button while sending, and keeps its name", async () => {
    let finish = (_result: LinkResult) => {};
    open(action, new Promise<LinkResult>((resolve) => (finish = resolve)));
    fireEvent.click(button(action)!);
    const sending = button(action)!;
    expect(sending.querySelector(".loading-dots")).toHaveAttribute("aria-hidden", "true");
    expect(screen.getByRole("status")).toHaveTextContent(links.sending);
    expect(screen.getByRole("status")).toHaveClass("visually-hidden");
    await act(async () => finish("failed"));
    expect(button(action)!.querySelector(".loading-dots")).toBeNull();
    expect(screen.getByRole("status")).not.toHaveClass("visually-hidden");
  });

  it("says so when the link was cut off", () => {
    open(action, "done", null);
    expect(screen.getByText(links.missing)).toBeInTheDocument();
    expect(button(action)).not.toBeInTheDocument();
  });
});

describe("result focus", () => {
  // jsdom doesn't apply :focus-visible, so check the rule itself: the global ring is an outline plus a box-shadow.
  it("draws no focus ring around the result the page focuses by script", () => {
    const rule = /\.link-result:focus\s*\{([^}]*)\}/.exec(css)?.[1] ?? "";
    expect(rule).toMatch(/outline:\s*none/);
    expect(rule).toMatch(/box-shadow:\s*none/);
  });
});
