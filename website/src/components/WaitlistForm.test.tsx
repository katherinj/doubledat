import { act, fireEvent, render, screen, within } from "@testing-library/react";
import { startAnalytics } from "../analytics";
import { turnstileScript } from "../turnstile";
import { waitlist } from "../content";
import type { SendWaitlist } from "../waitlist-api";
import { WaitlistForm } from "./WaitlistForm";

const emailBox = () => screen.getByRole("textbox", { name: "Email" });
const select = (name: string) => screen.getByRole("combobox", { name });
const checkbox = (name: RegExp) => screen.getByRole("checkbox", { name });
const fill = (field: HTMLElement, value: string) => fireEvent.change(field, { target: { value } });
const press = (name: string) => fireEvent.click(screen.getByRole("button", { name }));
const choices = (name: string) =>
  within(select(name))
    .getAllByRole("option")
    .map((option) => option.textContent);

function openStepTwo(email = "friend@example.test") {
  fill(emailBox(), email);
  press("Next");
}

function answerRequired() {
  fill(select("State"), "NY");
  fireEvent.click(checkbox(/18 or older/));
  fireEvent.click(checkbox(/Email me when/));
}

describe("waitlist step 1", () => {
  it("starts loading Turnstile only after a valid Next on an open form", () => {
    const script = () => document.querySelector(`script[src="${turnstileScript}"]`);
    const closed = render(<WaitlistForm />);
    openStepTwo();
    expect(script()).toBeNull();
    closed.unmount();

    const send = vi.fn();
    render(<WaitlistForm send={send} />);
    expect(script()).toBeNull();
    openStepTwo("friend@example");
    expect(script()).toBeNull();
    openStepTwo();
    expect(script()).not.toBeNull();
    expect(send).not.toHaveBeenCalled();
    script()?.dispatchEvent(new Event("error"));
    expect(screen.getByRole("button", { name: "Save my spot" })).toBeEnabled();
  });

  it("shows only the email, the Next button and what comes after", () => {
    render(<WaitlistForm />);
    expect(emailBox()).toBeRequired();
    expect(emailBox()).toHaveAttribute("autocomplete", "email");
    expect(screen.getByText("Step 1 of 2 · Choose your area next.")).toBeInTheDocument();
    expect(screen.queryByRole("combobox")).not.toBeInTheDocument();
  });

  it("gives Next the same pink button as Save my spot", () => {
    render(<WaitlistForm />);
    const next = screen.getByRole("button", { name: "Next" });
    expect(next).toHaveTextContent("Next →");
    expect(next.className).toBe("button");
    openStepTwo();
    expect(screen.getByRole("button", { name: "Save my spot" }).className).toBe("button");
  });

  it("stays put and explains when the email isn't valid", () => {
    render(<WaitlistForm />);
    openStepTwo("friend@example");
    expect(emailBox()).toBeInvalid();
    expect(emailBox()).toHaveAccessibleDescription(/Check your email address/);
    expect(emailBox()).toHaveFocus();
    expect(emailBox()).toHaveValue("friend@example");
    fill(emailBox(), "friend@example.test");
    expect(emailBox()).not.toHaveAttribute("aria-invalid");
  });

  it("goes on when Enter submits the form", () => {
    render(<WaitlistForm />);
    fill(emailBox(), "friend+duo@example.test");
    fireEvent.submit(emailBox());
    expect(screen.getByRole("group", { name: "Where would you use Double Dat? Step 2 of 2" })).toHaveFocus();
    expect(screen.getByText("friend+duo@example.test")).toBeInTheDocument();
  });
});

describe("waitlist step 2", () => {
  it("shows every question at once, with nothing picked for you", () => {
    render(<WaitlistForm />);
    openStepTwo();
    for (const name of ["State", "City or borough", "Which phone do you use?", "How did you hear about us?"]) {
      expect(select(name)).toHaveValue("");
    }
    expect(select("State")).toBeRequired();
    expect(select("City or borough")).toBeDisabled();
    for (const name of ["City or borough", "Which phone do you use?", "How did you hear about us?"]) {
      expect(select(name)).not.toBeRequired();
    }
    expect(screen.getAllByRole("checkbox")).toHaveLength(2);
    for (const box of screen.getAllByRole("checkbox")) {
      expect(box).not.toBeChecked();
      expect(box).toBeRequired();
    }
    expect(screen.queryByText(/\((required|optional)\)/i)).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Privacy notice/ })).toHaveAttribute("href", "/privacy/");
  });

  it("offers the picked state's cities and forgets the city when the state changes", () => {
    render(<WaitlistForm />);
    openStepTwo();
    fill(select("State"), "NY");
    expect(choices("City or borough")).toContain("Brooklyn");
    fill(select("City or borough"), "brooklyn");
    fill(select("State"), "NJ");
    expect(select("City or borough")).toHaveValue("");
    expect(choices("City or borough")).toContain("Hoboken");
    expect(choices("City or borough")).not.toContain("Brooklyn");
  });

  it.each(["NY", "NJ", "PA"])("lists the cities of %s alphabetically, with Other city last", (state) => {
    render(<WaitlistForm />);
    openStepTwo();
    fill(select("State"), state);
    const cities = choices("City or borough").slice(1);
    expect(cities.at(-1)).toBe("Other city");
    const names = cities.slice(0, -1).map((city) => city?.replace(/^The /, "") ?? "");
    expect(names).toEqual([...names].sort((a, b) => a.localeCompare(b)));
  });

  it("offers the founders first, and their home towns", () => {
    render(<WaitlistForm />);
    openStepTwo();
    expect(choices("How did you hear about us?")[1]).toBe("Michelle & Kat");
    fill(select("State"), "NJ");
    expect(choices("City or borough")).toEqual(expect.arrayContaining(["East Windsor", "Hightstown"]));
  });

  it("asks for a state by name when it isn't listed", () => {
    render(<WaitlistForm />);
    openStepTwo();
    fill(select("State"), "OTHER");
    expect(screen.getByRole("textbox", { name: "Which state or region?" })).toBeRequired();
    expect(screen.getByRole("textbox", { name: "City or town" })).not.toBeRequired();
    expect(screen.queryByRole("combobox", { name: "City or borough" })).not.toBeInTheDocument();

    fill(screen.getByRole("textbox", { name: "Which state or region?" }), "Ohio");
    fill(select("State"), "PA");
    fill(select("State"), "OTHER");
    expect(screen.getByRole("textbox", { name: "Which state or region?" })).toHaveValue("");
  });

  it("offers a text box for a city that isn't listed", () => {
    render(<WaitlistForm />);
    openStepTwo();
    fill(select("State"), "NY");
    expect(screen.queryByRole("textbox")).not.toBeInTheDocument();
    fill(select("City or borough"), "other");
    expect(screen.getByRole("textbox", { name: "City or town" })).not.toBeRequired();
    fill(select("City or borough"), "queens");
    expect(screen.queryByRole("textbox")).not.toBeInTheDocument();
  });

  it("keeps every answer while the email is edited", () => {
    render(<WaitlistForm />);
    openStepTwo();
    answerRequired();
    fill(select("City or borough"), "queens");
    fill(select("Which phone do you use?"), "both");
    press("Edit your email");
    expect(emailBox()).toHaveFocus();
    expect(emailBox()).toHaveValue("friend@example.test");

    openStepTwo("new@example.test");
    expect(screen.getByText("new@example.test")).toBeInTheDocument();
    expect(select("State")).toHaveValue("NY");
    expect(select("City or borough")).toHaveValue("queens");
    expect(select("Which phone do you use?")).toHaveValue("both");
    for (const box of screen.getAllByRole("checkbox")) expect(box).toBeChecked();
  });

  it("marks each missing answer and moves to the first one", () => {
    const send = vi.fn();
    render(<WaitlistForm send={send} />);
    openStepTwo();
    press("Save my spot");
    expect(select("State")).toHaveFocus();
    expect(select("State")).toHaveAccessibleDescription(/Pick your state/);
    expect(checkbox(/18 or older/)).toHaveAccessibleDescription(/18 and up/);
    expect(checkbox(/Email me when/)).toHaveAccessibleDescription(/Check this box/);
    expect(select("Which phone do you use?")).not.toHaveAttribute("aria-invalid");
    expect(screen.getByRole("status")).toHaveTextContent("Fix the answers marked above");

    fill(select("State"), "NY");
    expect(select("State")).not.toHaveAttribute("aria-invalid");
    expect(checkbox(/18 or older/)).toBeInvalid();
    expect(send).not.toHaveBeenCalled();
  });
});

describe("sending the waitlist form", () => {
  it("sends the typed answers once, even when pressed twice", async () => {
    let finish = (_saved: boolean) => {};
    const send = vi.fn(() => new Promise<boolean>((resolve) => (finish = resolve)));
    render(<WaitlistForm send={send} />);
    openStepTwo(" friend@example.test ");
    answerRequired();
    fill(select("City or borough"), "other");
    fill(screen.getByRole("textbox", { name: "City or town" }), " Ithaca ");
    fill(select("How did you hear about us?"), "friend");
    press("Save my spot");
    press("Save my spot");

    expect(screen.getByRole("status")).toHaveTextContent("Saving your spot");
    expect(screen.getByRole("button", { name: "Save my spot" })).toHaveAttribute("aria-disabled", "true");
    expect(send).toHaveBeenCalledOnce();
    expect(send).toHaveBeenCalledWith(
      {
        email: "friend@example.test",
        state_code: "NY",
        city_code: "other",
        custom_state: null,
        custom_city: "Ithaca",
        platform: null,
        referral_source: "friend",
        adult_confirmed: true,
        email_consent: true,
        consent_version: waitlist.consentVersion,
      },
      expect.any(HTMLElement),
      expect.any(Function),
    );
    await act(async () => finish(true));
    expect(screen.getByRole("heading", { name: "Check your inbox!" })).toHaveFocus();
  });

  it("shows loading dots in the button while saving, and keeps its name", async () => {
    let finish = (_saved: boolean) => {};
    let ask = () => {};
    const send: SendWaitlist = (_submission, _challenge, onAsk) => {
      ask = onAsk;
      return new Promise((resolve) => (finish = resolve));
    };
    render(<WaitlistForm send={send} />);
    openStepTwo();
    answerRequired();
    press("Save my spot");
    const button = screen.getByRole("button", { name: "Save my spot" });
    expect(button.querySelector(".loading-dots")).toHaveAttribute("aria-hidden", "true");
    expect(screen.getByRole("status")).toHaveClass("visually-hidden");

    act(() => ask());
    expect(screen.getByRole("status")).toHaveTextContent(waitlist.asking);
    expect(screen.getByRole("status")).not.toHaveClass("visually-hidden");

    await act(async () => finish(false));
    expect(button.querySelector(".loading-dots")).toBeNull();
    expect(screen.getByRole("status")).toHaveTextContent(waitlist.failed);
    expect(screen.getByRole("status")).not.toHaveClass("visually-hidden");
  });

  it("gives the same new and returning signup guidance without exposing the submitted address", async () => {
    render(<WaitlistForm send={async () => true} />);
    openStepTwo();
    answerRequired();
    press("Save my spot");
    const heading = await screen.findByRole("heading", { name: "Check your inbox!" });
    expect(heading).toHaveAccessibleDescription(/tap the link.*Already confirmed.*spam folder.*10 minutes/);
    expect(screen.queryByText(/friend@example.test/)).not.toBeInTheDocument();
  });

  it("says what to do when the bot check needs the visitor", async () => {
    let finish = (_saved: boolean) => {};
    const send: SendWaitlist = (_submission, _challenge, onAsk) => {
      onAsk();
      return new Promise<boolean>((resolve) => (finish = resolve));
    };
    render(<WaitlistForm send={send} />);
    openStepTwo();
    answerRequired();
    press("Save my spot");
    expect(screen.getByRole("status")).toHaveTextContent("finish the box above");
    expect(screen.getByRole("button", { name: "Save my spot" })).toHaveAttribute("aria-disabled", "true");
    await act(async () => finish(true));
    expect(screen.getByRole("heading", { name: "Check your inbox!" })).toHaveFocus();
  });

  it.each([
    ["wasn't saved", () => Promise.resolve(false)],
    ["couldn't be sent", () => Promise.reject(new Error("offline"))],
  ])("keeps the answers when the signup %s", async (_, send) => {
    render(<WaitlistForm send={send} />);
    openStepTwo();
    answerRequired();
    await act(async () => press("Save my spot"));
    expect(screen.getByRole("status")).toHaveTextContent("That didn't go through");
    expect(select("State")).toHaveValue("NY");
    expect(screen.getByRole("button", { name: "Save my spot" })).toHaveAttribute("aria-disabled", "false");
  });

  it("says the waitlist isn't open, and keeps the answers out of storage, logs, analytics and the network", () => {
    const fetchMock = vi.fn();
    vi.stubGlobal("fetch", fetchMock);
    const logs = (["log", "info", "warn", "error"] as const).map((level) => vi.spyOn(console, level));
    startAnalytics("G-TEST123");
    const before = JSON.stringify((window as Window & { dataLayer?: unknown[] }).dataLayer);
    const address = location.href;

    render(<WaitlistForm />);
    openStepTwo();
    answerRequired();
    press("Save my spot");

    expect(screen.getByRole("status")).toHaveTextContent("didn't save anything you entered");
    expect(fetchMock).not.toHaveBeenCalled();
    for (const log of logs) expect(log).not.toHaveBeenCalled();
    expect(JSON.stringify((window as Window & { dataLayer?: unknown[] }).dataLayer)).toBe(before);
    expect(location.href).toBe(address);
    expect(localStorage).toHaveLength(0);
    expect(sessionStorage).toHaveLength(0);
    expect(document.cookie).toBe("");
    vi.unstubAllGlobals();
    vi.restoreAllMocks();
  });
});
