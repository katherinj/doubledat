import { type Ref, useEffect, useId, useRef } from "react";
import { waitlist } from "../content";
import { maxLength, pickCity, pickState, type WaitlistErrors, type WaitlistValues } from "../waitlist-form";
import { citiesIn, otherCity, states } from "../waitlist-locations";
import { BusyLabel } from "./BusyLabel";
import { CheckField, SelectField, TextField } from "./Field";

/** Step 2 of the waitlist form. The fields' names are the keys of WaitlistValues. */
export function WaitlistDetails({
  values,
  errors,
  sending,
  challenge,
  note,
  onChange,
  onEdit,
}: {
  values: WaitlistValues;
  errors: WaitlistErrors;
  sending: boolean;
  /** Where the bot check shows its box, if it needs one. */
  challenge: Ref<HTMLDivElement>;
  note: string;
  onChange: (change: Partial<WaitlistValues>) => void;
  onEdit: () => void;
}) {
  const titleId = useId();
  const group = useRef<HTMLDivElement>(null);
  // The button that had focus is gone. Screen readers read the group's title when it gets focus.
  useEffect(() => group.current?.focus({ preventScroll: true }), []);

  return (
    <div ref={group} className="waitlist-details" role="group" aria-labelledby={titleId} tabIndex={-1}>
      <div className="waitlist-details-inner">
        <p id={titleId} className="waitlist-title">
          <span>{waitlist.title}</span>{" "}
          <span className="waitlist-step" aria-hidden="true">
            {waitlist.stepTwo.short}
          </span>
          <span className="visually-hidden">{waitlist.stepTwo.full}</span>
        </p>
        <div className="waitlist-email">
          <span>{values.email.trim()}</span>
          <button type="button" aria-label={waitlist.editLabel} onClick={onEdit}>
            {waitlist.edit}
          </button>
        </div>
        <LocationFields values={values} errors={errors} onChange={onChange} />
        <SelectField
          {...waitlist.platform}
          name="platform"
          value={values.platform}
          onChange={(platform) => onChange({ platform })}
        />
        <SelectField
          {...waitlist.referral}
          name="referral_source"
          value={values.referral_source}
          onChange={(referral_source) => onChange({ referral_source })}
        />
        <CheckField
          label={waitlist.adult.label}
          name="adult_confirmed"
          required
          error={errors.adult_confirmed}
          checked={values.adult_confirmed}
          onChange={(adult_confirmed) => onChange({ adult_confirmed })}
        />
        <CheckField
          label={waitlist.consent.label}
          name="email_consent"
          required
          error={errors.email_consent}
          checked={values.email_consent}
          onChange={(email_consent) => onChange({ email_consent })}
        />
        <div ref={challenge} className="waitlist-challenge" />
        <button className="button" type="submit" aria-disabled={sending}>
          <BusyLabel busy={sending} label={waitlist.button} />
        </button>
        {/* The dots show progress; screen readers hear it from here. */}
        <p className={note === waitlist.sending ? "visually-hidden" : "waitlist-status"} role="status">
          {note}
        </p>
        {/* A new tab, because the answers are only in this page's memory. */}
        <a className="waitlist-privacy" href="/privacy/" target="_blank" rel="noopener">
          {waitlist.privacy}
          <span className="visually-hidden"> {waitlist.newTab}</span>
        </a>
      </div>
    </div>
  );
}

function LocationFields({
  values,
  errors,
  onChange,
}: {
  values: WaitlistValues;
  errors: WaitlistErrors;
  onChange: (change: Partial<WaitlistValues>) => void;
}) {
  const isOtherState = values.state_code === "OTHER";
  return (
    <div className="waitlist-location">
      <SelectField
        label={waitlist.state.label}
        placeholder={waitlist.state.placeholder}
        name="state_code"
        required
        options={states}
        error={errors.state_code}
        value={values.state_code}
        onChange={(state) => onChange(pickState(state))}
      />
      {isOtherState ? (
        <TextField
          label={waitlist.customState.label}
          placeholder={waitlist.customState.placeholder}
          name="custom_state"
          className="field-new"
          required
          maxLength={maxLength.custom_state}
          error={errors.custom_state}
          value={values.custom_state}
          onChange={(custom_state) => onChange({ custom_state })}
        />
      ) : (
        <SelectField
          {...waitlist.city}
          name="city_code"
          options={citiesIn(values.state_code)}
          disabled={!values.state_code}
          value={values.city_code}
          onChange={(city) => onChange(pickCity(city))}
        />
      )}
      {(isOtherState || values.city_code === otherCity) && (
        <TextField
          {...waitlist.customCity}
          name="custom_city"
          className="field-new field-wide"
          maxLength={maxLength.custom_city}
          value={values.custom_city}
          onChange={(custom_city) => onChange({ custom_city })}
        />
      )}
    </div>
  );
}
