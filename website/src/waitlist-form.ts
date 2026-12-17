// The waitlist form's rules: what each answer may be, and what gets sent. No React here.
import { waitlist } from "./content";
import { citiesIn, otherCity, type StateCode } from "./waitlist-locations";

export type Platform = (typeof waitlist.platform.options)[number]["value"];
export type ReferralSource = (typeof waitlist.referral.options)[number]["value"];

/** What is in the form while someone fills it in. "" means not answered. */
export type WaitlistValues = {
  email: string;
  state_code: StateCode | "";
  city_code: string;
  custom_state: string;
  custom_city: string;
  platform: Platform | "";
  referral_source: ReferralSource | "";
  adult_confirmed: boolean;
  email_consent: boolean;
};

/** What the backend receives. It adds the timestamps, confirmation status and ids itself. */
export type WaitlistSubmission = {
  email: string;
  state_code: StateCode;
  city_code: string | null;
  custom_state: string | null;
  custom_city: string | null;
  platform: Platform | null;
  referral_source: ReferralSource | null;
  adult_confirmed: true;
  email_consent: true;
  /** Which wording they agreed to. */
  consent_version: string;
};

export type WaitlistErrors = Partial<Record<keyof WaitlistValues, string>>;

export const emptyValues: WaitlistValues = {
  email: "",
  state_code: "",
  city_code: "",
  custom_state: "",
  custom_city: "",
  platform: "",
  referral_source: "",
  adult_confirmed: false,
  email_consent: false,
};

export const maxLength = { email: 254, custom_state: 80, custom_city: 100 };

/** A light check for typos. Only the confirmation email can prove an address is real. */
export function isEmail(text: string): boolean {
  const email = text.trim();
  return email.length <= maxLength.email && /^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$/.test(email);
}

/** The cities belong to the old state, so a new one clears them. */
export function pickState(state_code: StateCode | ""): Partial<WaitlistValues> {
  return { state_code, city_code: "", custom_state: "", custom_city: "" };
}

export function pickCity(city_code: string): Partial<WaitlistValues> {
  return { city_code, custom_city: "" };
}

export type WaitlistCheck = { submission: WaitlistSubmission } | { errors: WaitlistErrors };

/** Either everything ready to send, or a message for each answer that needs fixing. */
export function checkWaitlist(values: WaitlistValues): WaitlistCheck {
  const { state_code, adult_confirmed, email_consent } = values;
  const isOtherState = state_code === "OTHER";
  const custom_state = isOtherState ? values.custom_state.trim() : "";

  if (
    isEmail(values.email) &&
    state_code &&
    (!isOtherState || custom_state) &&
    adult_confirmed &&
    email_consent
  ) {
    const city_code = citiesIn(state_code).find((city) => city.value === values.city_code)?.value ?? null;
    const typesCity = isOtherState || city_code === otherCity;
    return {
      submission: {
        email: values.email.trim(),
        state_code,
        city_code,
        custom_state: custom_state || null,
        custom_city: (typesCity && values.custom_city.trim()) || null,
        platform: values.platform || null,
        referral_source: values.referral_source || null,
        adult_confirmed,
        email_consent,
        consent_version: waitlist.consentVersion,
      },
    };
  }

  const errors: WaitlistErrors = {};
  if (!isEmail(values.email)) errors.email = waitlist.email.error;
  if (!state_code) errors.state_code = waitlist.state.error;
  if (isOtherState && !custom_state) errors.custom_state = waitlist.customState.error;
  if (!adult_confirmed) errors.adult_confirmed = waitlist.adult.error;
  if (!email_consent) errors.email_consent = waitlist.consent.error;
  return { errors };
}
