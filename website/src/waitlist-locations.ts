// The places the waitlist form offers. Components only use `states` and `citiesIn`, so a Supabase reference table can
// replace these lists without changing the form. Values are saved with each signup: labels may change, values may not.

export type Option<Value extends string = string> = { readonly value: Value; readonly label: string };

export type StateCode = "NY" | "NJ" | "PA" | "OTHER";

export const states: readonly Option<StateCode>[] = [
  { value: "NY", label: "New York" },
  { value: "NJ", label: "New Jersey" },
  { value: "PA", label: "Pennsylvania" },
  { value: "OTHER", label: "Other" },
];

/** The city value that asks for the city's name instead. */
export const otherCity = "other";

const cities: Record<StateCode, readonly Option[]> = {
  NY: [
    { value: "manhattan", label: "Manhattan" },
    { value: "brooklyn", label: "Brooklyn" },
    { value: "queens", label: "Queens" },
    { value: "bronx", label: "The Bronx" },
    { value: "staten_island", label: "Staten Island" },
    { value: "yonkers", label: "Yonkers" },
    { value: "white_plains", label: "White Plains" },
    { value: "buffalo", label: "Buffalo" },
    { value: "albany", label: "Albany" },
    { value: "rochester", label: "Rochester" },
    { value: "syracuse", label: "Syracuse" },
    { value: otherCity, label: "Other city" },
  ],
  NJ: [
    { value: "hoboken", label: "Hoboken" },
    { value: "jersey_city", label: "Jersey City" },
    { value: "newark", label: "Newark" },
    { value: "elizabeth", label: "Elizabeth" },
    { value: "montclair", label: "Montclair" },
    { value: "morristown", label: "Morristown" },
    { value: "paterson", label: "Paterson" },
    { value: "hackensack", label: "Hackensack" },
    { value: "fort_lee", label: "Fort Lee" },
    { value: "new_brunswick", label: "New Brunswick" },
    { value: "edison", label: "Edison" },
    { value: "princeton", label: "Princeton" },
    { value: "trenton", label: "Trenton" },
    { value: "cherry_hill", label: "Cherry Hill" },
    { value: "atlantic_city", label: "Atlantic City" },
    { value: otherCity, label: "Other city" },
  ],
  PA: [
    { value: "philadelphia", label: "Philadelphia" },
    { value: "pittsburgh", label: "Pittsburgh" },
    { value: "allentown", label: "Allentown" },
    { value: "bethlehem", label: "Bethlehem" },
    { value: "easton", label: "Easton" },
    { value: "harrisburg", label: "Harrisburg" },
    { value: "lancaster", label: "Lancaster" },
    { value: "reading", label: "Reading" },
    { value: "scranton", label: "Scranton" },
    { value: "wilkes_barre", label: "Wilkes-Barre" },
    { value: "west_chester", label: "West Chester" },
    { value: "king_of_prussia", label: "King of Prussia" },
    { value: "state_college", label: "State College" },
    { value: otherCity, label: "Other city" },
  ],
  OTHER: [],
};

/** Empty until a state is picked, and for "Other", where people type their city instead. */
export function citiesIn(state: StateCode | ""): readonly Option[] {
  return state ? cities[state] : [];
}
