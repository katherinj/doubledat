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

// Alphabetical, ignoring "The", with "Other city" last.
const cities: Record<StateCode, readonly Option[]> = {
  NY: [
    { value: "albany", label: "Albany" },
    { value: "bronx", label: "The Bronx" },
    { value: "brooklyn", label: "Brooklyn" },
    { value: "buffalo", label: "Buffalo" },
    { value: "manhattan", label: "Manhattan" },
    { value: "queens", label: "Queens" },
    { value: "rochester", label: "Rochester" },
    { value: "staten_island", label: "Staten Island" },
    { value: "syracuse", label: "Syracuse" },
    { value: "white_plains", label: "White Plains" },
    { value: "yonkers", label: "Yonkers" },
    { value: otherCity, label: "Other city" },
  ],
  NJ: [
    { value: "atlantic_city", label: "Atlantic City" },
    { value: "cherry_hill", label: "Cherry Hill" },
    { value: "east_windsor", label: "East Windsor" },
    { value: "edison", label: "Edison" },
    { value: "elizabeth", label: "Elizabeth" },
    { value: "fort_lee", label: "Fort Lee" },
    { value: "hackensack", label: "Hackensack" },
    { value: "hightstown", label: "Hightstown" },
    { value: "hoboken", label: "Hoboken" },
    { value: "jersey_city", label: "Jersey City" },
    { value: "montclair", label: "Montclair" },
    { value: "morristown", label: "Morristown" },
    { value: "new_brunswick", label: "New Brunswick" },
    { value: "newark", label: "Newark" },
    { value: "paterson", label: "Paterson" },
    { value: "princeton", label: "Princeton" },
    { value: "trenton", label: "Trenton" },
    { value: otherCity, label: "Other city" },
  ],
  PA: [
    { value: "allentown", label: "Allentown" },
    { value: "bethlehem", label: "Bethlehem" },
    { value: "easton", label: "Easton" },
    { value: "harrisburg", label: "Harrisburg" },
    { value: "king_of_prussia", label: "King of Prussia" },
    { value: "lancaster", label: "Lancaster" },
    { value: "philadelphia", label: "Philadelphia" },
    { value: "pittsburgh", label: "Pittsburgh" },
    { value: "reading", label: "Reading" },
    { value: "scranton", label: "Scranton" },
    { value: "state_college", label: "State College" },
    { value: "west_chester", label: "West Chester" },
    { value: "wilkes_barre", label: "Wilkes-Barre" },
    { value: otherCity, label: "Other city" },
  ],
  OTHER: [],
};

/** Empty until a state is picked, and for "Other", where people type their city instead. */
export function citiesIn(state: StateCode | ""): readonly Option[] {
  return state ? cities[state] : [];
}
