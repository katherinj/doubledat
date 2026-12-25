import { waitlist } from "./content";
import { checkWaitlist, emptyValues, isEmail, pickCity, pickState, type WaitlistValues } from "./waitlist-form";
import { citiesIn, states } from "./waitlist-locations";

const ready: WaitlistValues = {
  ...emptyValues,
  email: "friend@example.test",
  state_code: "NY",
  adult_confirmed: true,
  email_consent: true,
};
const submission = (values: WaitlistValues) => {
  const result = checkWaitlist(values);
  return "submission" in result ? result.submission : undefined;
};
const errors = (values: WaitlistValues) => {
  const result = checkWaitlist(values);
  return "errors" in result ? Object.keys(result.errors) : [];
};

describe("waitlist email", () => {
  it.each(["you@email.com", "  you+dates@email.co.uk ", "o'neil@mail.example.com", "josé@exämple.com"])("accepts %s", (email) =>
    expect(isEmail(email)).toBe(true),
  );
  it.each(["", "   ", "you", "you@", "you@email", "@email.com", "you@email..com", "a b@email.com", `${"a".repeat(250)}@b.co`])(
    "rejects %s",
    (email) => expect(isEmail(email)).toBe(false),
  );
});

describe("waitlist locations", () => {
  it("offers the launch states and their cities", () => {
    expect(states.map((state) => state.value)).toEqual(["NY", "NJ", "PA", "OTHER"]);
    expect(citiesIn("NY")).toHaveLength(12);
    expect(citiesIn("NJ")).toHaveLength(18);
    expect(citiesIn("PA")).toHaveLength(14);
    expect(citiesIn("")).toEqual([]);
    expect(citiesIn("OTHER")).toEqual([]);
  });

  it.each(["NY", "NJ", "PA"] as const)("gives every %s city its own value and ends with Other city", (state) => {
    const values = citiesIn(state).map((city) => city.value);
    expect(new Set(values).size).toBe(values.length);
    for (const value of values) expect(value).toMatch(/^[a-z_]+$/);
    expect(values.at(-1)).toBe("other");
  });

  it("clears answers that belonged to the previous state or city", () => {
    expect(pickState("NJ")).toEqual({ state_code: "NJ", city_code: "", custom_state: "", custom_city: "" });
    expect(pickCity("hoboken")).toEqual({ city_code: "hoboken", custom_city: "" });
  });
});

describe("waitlist submission", () => {
  it("needs only the email, state and both checkboxes, and sends the rest as null", () => {
    expect(submission({ ...ready, email: " friend@example.test " })).toEqual({
      email: "friend@example.test",
      state_code: "NY",
      city_code: null,
      custom_state: null,
      custom_city: null,
      platform: null,
      referral_source: null,
      adult_confirmed: true,
      email_consent: true,
      consent_version: waitlist.consentVersion,
    });
  });

  it("names every required answer that is missing", () => {
    expect(errors(emptyValues)).toEqual(["email", "state_code", "adult_confirmed", "email_consent"]);
  });

  it("needs a real answer for a state that isn't listed", () => {
    expect(errors({ ...ready, state_code: "OTHER", custom_state: "   " })).toEqual(["custom_state"]);
    expect(submission({ ...ready, state_code: "OTHER", custom_state: " Québec ", custom_city: " L'Île-Perrot " })).toMatchObject({
      state_code: "OTHER",
      city_code: null,
      custom_state: "Québec",
      custom_city: "L'Île-Perrot",
    });
  });

  it("keeps a typed city only when Other city is picked", () => {
    expect(submission({ ...ready, city_code: "other", custom_city: " Ithaca " })).toMatchObject({
      city_code: "other",
      custom_city: "Ithaca",
    });
    expect(submission({ ...ready, city_code: "other", custom_city: "  " })?.custom_city).toBeNull();
  });

  it("drops answers from fields that aren't showing", () => {
    expect(submission({ ...ready, city_code: "queens", custom_city: "Ithaca", custom_state: "Ohio" })).toMatchObject({
      city_code: "queens",
      custom_city: null,
      custom_state: null,
    });
    expect(submission({ ...ready, city_code: "hoboken" })?.city_code).toBeNull();
  });
});
