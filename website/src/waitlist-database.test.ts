import { waitlist } from "./content";
import { citiesIn, states } from "./waitlist-locations";

// Every waitlist migration, so codes and wording added later count too.
const sql = Object.entries(
  import.meta.glob<string>("../../supabase/migrations/*waitlist*.sql", { query: "?raw", import: "default", eager: true }),
)
  .sort(([a], [b]) => a.localeCompare(b))
  .map(([, text]) => text)
  .join("\n");

const quoted = (text = "") => [...text.matchAll(/'((?:[^']|'')*)'/g)].map((match) => (match[1] ?? "").replaceAll("''", "'"));
/** The values a column may have, from its check. */
const allowed = (column: string) => quoted(new RegExp(`${column} text check \\(${column} in \\(([^)]*)\\)`).exec(sql)?.[1]);
const inserts = (table: string) =>
  [...sql.matchAll(new RegExp(`insert into private\\.${table} \\([^)]*\\) values([^;]*);`, "g"))].map((match) => match[1]);

describe("waitlist form and database", () => {
  it("offer the same states and cities", () => {
    expect(allowed("state_code")).toEqual(states.map((state) => state.value));
    const codes = inserts("waitlist_cities").flatMap(quoted);
    const saved = codes.flatMap((code, index) => (index % 2 === 0 ? [`${code} ${codes[index + 1]}`] : []));
    const offered = states.flatMap((state) => citiesIn(state.value).map((city) => `${state.value} ${city.value}`));
    expect(offered).toHaveLength(42);
    expect(saved.sort()).toEqual(offered.sort());
  });

  it("offer the same phones and referral sources", () => {
    expect(allowed("platform")).toEqual(waitlist.platform.options.map((option) => option.value));
    expect(allowed("referral_source")).toEqual(waitlist.referral.options.map((option) => option.value));
  });

  it("use the same age and consent wording", () => {
    const [version, adult, consent] = quoted(inserts("waitlist_notices").at(-1));
    expect(version).toBe(waitlist.consentVersion);
    expect(adult).toBe(waitlist.adult.label);
    expect(consent).toBe(waitlist.consent.label);
  });
});
