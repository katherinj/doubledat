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
  const sending = useRef(false);
  const message = useRef<HTMLDivElement>(null);
  const text = links[action];
  const isOver = token === null || status === "done" || status === "dead";

  const confirmed = action === "confirm" && status === "done";

  useEffect(() => {
    if (status === "done" || status === "dead") message.current?.focus();
  }, [status]);

  const submit = useCallback(async () => {
    // The ref also guards against Strict Mode replaying the effect before the next render.
    if (token === null || sending.current) return;
    sending.current = true;
    setStatus("sending");
    setStatus(await follow(action, token));
    sending.current = false;
  }, [action, token, follow]);

  useEffect(() => {
    if (action === "confirm" && status === "idle") void submit();
  }, [action, status, submit]);

  let { title, body }: { title: string[]; body: string } = text;
  if (token === null) [title, body] = [links.badTitle, links.missing];
  else if (status === "done") ({ title, body } = text.done);
  else if (status === "dead") [title, body] = [links.badTitle, text.dead];
  else if (action === "confirm" && status === "failed") [title, body] = [links.confirm.failedTitle, links.failed];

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
            {confirmed && <ShareButton color="yellow" />}
            <div className="trouble-actions">
              {isOver ? (
                <a className="button button-yellow" href="/">
                  {links.home}
                </a>
              ) : action === "leave" || status === "failed" ? (
                <button type="button" className="button" aria-disabled={status === "sending"} onClick={submit}>
                  {text.button}
                </button>
              ) : null}
            </div>
            <p className="link-status" role="status">
              {action === "leave" && (status === "sending" || status === "failed") ? links[status] : ""}
            </p>
          </div>
          <Envelope className="closing-envelope" />
        </div>
      </main>
      <Footer year={year} />
    </>
  );
}
