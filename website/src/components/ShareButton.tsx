import { useEffect, useState } from "react";
import { share } from "../content";
import { Share } from "./Art";

/** Opens the phone's share sheet. Where there isn't one, copies the text and link instead. */
export function ShareButton({ color }: { color: "yellow" | "blue" }) {
  const [copy, setCopy] = useState<"copied" | "failed">();

  useEffect(() => {
    if (!copy) return;
    const timer = setTimeout(() => setCopy(undefined), 4000);
    return () => clearTimeout(timer);
  }, [copy]);

  async function handleClick() {
    if (navigator.share) {
      try {
        await navigator.share({ title: share.title, text: share.text, url: share.url });
        return;
      } catch (error) {
        // Closing the share sheet isn't a problem to solve; anything else falls back to copying.
        if (error instanceof DOMException && error.name === "AbortError") return;
      }
    }
    try {
      await navigator.clipboard.writeText(`${share.text} ${share.url}`);
      setCopy("copied");
    } catch {
      setCopy("failed");
    }
  }

  return (
    <button className={`button button-${color} share-button`} type="button" onClick={handleClick}>
      <Share />
      <span aria-live="polite">{copy ? share[copy] : share.button}</span>
    </button>
  );
}
