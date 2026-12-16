import { type FormEvent, useId, useState } from "react";
import { waitlist } from "../content";

/**
 * The waitlist isn't open yet, so this never sends or stores the address; it says so when someone tries.
 * The input has no `name` on purpose: if the form is sent before React loads, the email can't end up in the URL.
 */
export function Waitlist() {
  const noteId = useId();
  const [tried, setTried] = useState(false);

  function handleSubmit(event: FormEvent) {
    event.preventDefault();
    setTried(true);
  }

  return (
    <form className="waitlist" onSubmit={handleSubmit}>
      <div className="waitlist-row">
        <input
          type="email"
          required
          autoComplete="email"
          aria-label={waitlist.label}
          aria-describedby={noteId}
          placeholder={waitlist.placeholder}
        />
        <button className="button" type="submit">
          {waitlist.button}
        </button>
      </div>
      <p id={noteId} className="waitlist-note" role="status">
        {tried ? waitlist.notOpen : waitlist.note}
      </p>
    </form>
  );
}
