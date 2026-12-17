import { act, fireEvent, render, screen } from "@testing-library/react";
import { links } from "./content";
import { LinkPage } from "./LinkPage";
import type { LinkAction, LinkResult } from "./waitlist-api";

const token = "ab".repeat(32);

function open(action: LinkAction, result: LinkResult | Promise<LinkResult> = "done", given: string | null = token) {
  const follow = vi.fn(async () => result);
  render(<LinkPage action={action} token={given} follow={follow} year={2026} />);
  return follow;
}
const heading = () => screen.getByRole("heading", { level: 1 }).textContent;
const button = (action: LinkAction) => screen.queryByRole("button", { name: links[action].button });

describe.each(["confirm", "leave"] as const)("%s page", (action) => {
  it("does nothing until the button is pressed, because mail scanners open links", async () => {
    const follow = open(action);
    expect(screen.getByText(links[action].body)).toBeInTheDocument();
    expect(follow).not.toHaveBeenCalled();

    await act(async () => fireEvent.click(button(action)!));
    expect(follow).toHaveBeenCalledExactlyOnceWith(action, token);
    expect(heading()).toBe(links[action].done.title.join(" "));
    expect(screen.getByText(links[action].done.body).parentElement).toHaveFocus();
    expect(button(action)).not.toBeInTheDocument();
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

  it("says so when the link was cut off", () => {
    open(action, "done", null);
    expect(screen.getByText(links.missing)).toBeInTheDocument();
    expect(button(action)).not.toBeInTheDocument();
  });
});
