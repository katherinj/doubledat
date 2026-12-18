import { useCallback, useEffect, useRef, useState } from "react";
import { Envelope } from "./components/Art";
import { Footer } from "./components/Footer";
import { Header } from "./components/Header";
import { ShareButton } from "./components/ShareButton";
import { Sticker } from "./components/Sticker";
import { links } from "./content";
import type { FollowLink, LinkAction, LinkResult } from "./waitlist-api";

/** Confirmation starts on arrival. Leaving always requires a deliberate button press. */
export function LinkPage({
  action,
  token,
  follow,
  year,
}: {
  action: LinkAction;
  token: string | null;
  follow: FollowLink;
  year: number;
}) {
  const [status, setStatus] = useState<"idle" | "sending" | LinkResult>("idle");
  // Once a confirmation fails, its Try again button and heading stay put while it retries, so focus isn't lost.
  const [failures, setFailures] = useState(0);
  const sending = useRef(false);
  const message = useRef<HTMLDivElement>(null);
  const text = links[action];
  const isOver = token === null || status === "done" || status === "dead";
  const confirmed = action === "confirm" && status === "done";
  const confirmFailed = action === "confirm" && failures > 0 && !isOver;

  useEffect(() => {
    if (status === "done" || status === "dead") message.current?.focus();
  }, [status]);

  const submit = useCallback(async () => {
    // The ref also guards against Strict Mode replaying the effect before the next render.
    if (token === null || sending.current) return;
    sending.current = true;
    setStatus("sending");
    const result = await follow(action, token);
    if (result === "failed") setFailures((count) => count + 1);
    setStatus(result);
    sending.current = false;
  }, [action, token, follow]);

  useEffect(() => {
    if (action === "confirm" && status === "idle") void submit();
  }, [action, status, submit]);

  let { title, body }: { title: string[]; body: string } = text;
  if (token === null) [title, body] = [links.badTitle, links.missing];
  else if (status === "done") ({ title, body } = text.done);
  else if (status === "dead") [title, body] = [links.badTitle, text.dead];
  else if (confirmFailed) [title, body] = [links.confirm.failedTitle, links.confirm.failed];

  let statusLine = "";
  if (status === "sending" && (action === "leave" || confirmFailed)) statusLine = links.sending;
  else if (status === "failed" && action === "leave") statusLine = links.failed;
  // The failure text is already on the page, so only a repeat failure needs announcing.
  else if (status === "failed" && failures > 1) statusLine = links.confirm.stillFailed;

  return (
    <>
      <Header />
      <main className="band band-blue trouble">
        <div className="inner closing">
          <div>
            <div ref={message} tabIndex={-1} className="link-result">
              <h1 className="title">
                <Sticker lines={title} />
              </h1>
              <p className="closing-text" aria-live={action === "confirm" ? "polite" : undefined}>
                {body}
              </p>
            </div>
            <div className="trouble-actions">
              {confirmed && <ShareButton color="yellow" />}
              {isOver ? (
                <a className={`button ${confirmed ? "button-cream" : "button-yellow"}`} href="/">
                  {links.home}
                </a>
              ) : action === "leave" || confirmFailed ? (
                <>
                  <button type="button" className="button" aria-disabled={status === "sending"} onClick={submit}>
                    {/* While sending, dots stand in for the label; the label stays in place as the button's name. */}
                    <span className={status === "sending" ? "button-label is-loading" : "button-label"}>
                      {text.button}
                    </span>
                    {status === "sending" && (
                      <span className="loading-dots" aria-hidden="true">
                        <span />
                        <span />
                        <span />
                      </span>
                    )}
                  </button>
                  <a className="button button-cream" href="/">
                    {links.home}
                  </a>
                </>
              ) : null}
            </div>
            {/* The dots show progress; screen readers hear it from here. */}
            <p className={status === "sending" ? "link-status visually-hidden" : "link-status"} role="status">
              {statusLine}
            </p>
          </div>
          <Envelope className="closing-envelope" />
        </div>
      </main>
      <Footer year={year} />
    </>
  );
}
