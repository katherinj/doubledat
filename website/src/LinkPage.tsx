import { useEffect, useRef, useState } from "react";
import { Envelope } from "./components/Art";
import { Footer } from "./components/Footer";
import { Header } from "./components/Header";
import { Sticker } from "./components/Sticker";
import { links } from "./content";
import type { FollowLink, LinkAction, LinkResult } from "./waitlist-api";

/**
 * Where the confirmation email's links go. Nothing happens until the button is pressed: mail scanners open links by
 * themselves, and would otherwise confirm or remove people.
 */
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
  const sending = useRef(false);
  const message = useRef<HTMLDivElement>(null);
  const text = links[action];
  const isOver = token === null || status === "done" || status === "dead";

  // The button that had focus is gone, so move focus to the answer.
  useEffect(() => {
    if (status === "done" || status === "dead") message.current?.focus();
  }, [status]);

  async function handlePress() {
    if (token === null || sending.current) return;
    sending.current = true;
    setStatus("sending");
    setStatus(await follow(action, token));
    sending.current = false;
  }

  let { title, body }: { title: string[]; body: string } = text;
  if (token === null) [title, body] = [links.badTitle, links.missing];
  else if (status === "done") ({ title, body } = text.done);
  else if (status === "dead") [title, body] = [links.badTitle, text.dead];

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
              <p className="closing-text">{body}</p>
            </div>
            <div className="trouble-actions">
              {isOver ? (
                <a className="button button-yellow" href="/">
                  {links.home}
                </a>
              ) : (
                <button type="button" className="button" aria-disabled={status === "sending"} onClick={handlePress}>
                  {text.button}
                </button>
              )}
            </div>
            <p className="link-status" role="status">
              {status === "sending" || status === "failed" ? links[status] : ""}
            </p>
          </div>
          <Envelope className="closing-envelope" />
        </div>
      </main>
      <Footer year={year} />
    </>
  );
}
