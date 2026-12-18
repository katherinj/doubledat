import { type FormEvent, useId, useRef, useState } from "react";
import { waitlist } from "../content";
import { preloadTurnstile } from "../turnstile";
import {
  checkWaitlist,
  emptyValues,
  isEmail,
  maxLength,
  type WaitlistErrors,
  type WaitlistValues,
} from "../waitlist-form";
import type { SendWaitlist } from "../waitlist-api";
import { Field } from "./Field";
import { WaitlistDetails } from "./WaitlistDetails";

type Status = "idle" | "fix" | "sending" | "asking" | "sent" | "failed" | "notOpen";

/**
 * The two-step waitlist form. Answers stay in memory: nothing is stored in the browser, logged or sent to analytics.
 * Without `send` the waitlist is closed, and the form says nothing was saved instead of pretending.
 */
export function WaitlistForm({ send }: { send?: SendWaitlist }) {
  const guidanceId = useId();
  const [step, setStep] = useState<1 | 2>(1);
  const [edited, setEdited] = useState(false);
  const [values, setValues] = useState(emptyValues);
  const [errors, setErrors] = useState<WaitlistErrors>({});
  const [status, setStatus] = useState<Status>("idle");
  // State updates wait for the next render, so a quick second press could slip past `status`.
  const sending = useRef(false);
  const challenge = useRef<HTMLDivElement>(null);

  function change(changes: Partial<WaitlistValues>) {
    setValues((current) => ({ ...current, ...changes }));
    const answered = Object.keys(changes);
    setErrors((current) => Object.fromEntries(Object.entries(current).filter(([name]) => !answered.includes(name))));
    if (!sending.current) setStatus("idle");
  }

  function handleNext(form: HTMLFormElement) {
    if (isEmail(values.email)) {
      setErrors({});
      setStep(2);
      if (send) preloadTurnstile();
    } else {
      setErrors({ email: waitlist.email.error });
      form.querySelector("input")?.focus();
    }
  }

  async function handleSave(form: HTMLFormElement) {
    if (sending.current) return;
    const result = checkWaitlist(values);
    if ("errors" in result) {
      setErrors(result.errors);
      setStatus("fix");
      const first = [...form.elements].find((field) => (field.getAttribute("name") ?? "") in result.errors);
      if (first instanceof HTMLElement) first.focus();
      return;
    }
    setErrors({});
    if (!send || !challenge.current) {
      setStatus("notOpen");
      return;
    }
    sending.current = true;
    setStatus("sending");
    const saved = await send(result.submission, challenge.current, () => setStatus("asking")).catch(() => false);
    sending.current = false;
    setStatus(saved ? "sent" : "failed");
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (step === 1) handleNext(event.currentTarget);
    else void handleSave(event.currentTarget);
  }

  function handleEdit() {
    if (sending.current) return;
    setEdited(true);
    setStatus("idle");
    setStep(1);
  }

  if (status === "sent") {
    // The form is gone, so move focus here: that is also what makes screen readers read it.
    return (
      <div className="waitlist waitlist-sent">
        <h3 ref={(heading) => heading?.focus()} tabIndex={-1} aria-describedby={guidanceId}>
          {waitlist.sent.title}
        </h3>
        <div id={guidanceId}>
          <p>{waitlist.sent.first}</p>
          <p>{waitlist.sent.returning}</p>
          <p className="waitlist-help">{waitlist.sent.help}</p>
        </div>
      </div>
    );
  }

  return (
    <form className="waitlist" onSubmit={handleSubmit} noValidate>
      {step === 1 ? (
        <EmailStep
          email={values.email}
          error={errors.email}
          autoFocus={edited}
          onChange={(email) => change({ email })}
        />
      ) : (
        <WaitlistDetails
          values={values}
          errors={errors}
          sending={status === "sending" || status === "asking"}
          challenge={challenge}
          note={status === "idle" ? "" : waitlist[status]}
          onChange={change}
          onEdit={handleEdit}
        />
      )}
    </form>
  );
}

function EmailStep({
  email,
  error,
  autoFocus,
  onChange,
}: {
  email: string;
  error?: string;
  autoFocus: boolean;
  onChange: (email: string) => void;
}) {
  return (
    <>
      <Field label={waitlist.email.label} required error={error}>
        {(control) => (
          <div className="waitlist-row">
            {/* No `name` on purpose: if the form is sent before React loads, the email can't end up in the URL. */}
            <input
              {...control}
              className="control"
              type="email"
              required
              autoComplete="email"
              autoFocus={autoFocus}
              maxLength={maxLength.email}
              placeholder={waitlist.email.placeholder}
              value={email}
              onChange={(event) => onChange(event.target.value)}
            />
            <button className="button" type="submit">
              <span>
                {waitlist.next} <span aria-hidden="true">→</span>
              </span>
            </button>
          </div>
        )}
      </Field>
      <p className="waitlist-note">{waitlist.stepOne}</p>
    </>
  );
}
