import { openPrivacy, waitlist } from "./content";
import { citiesIn, states } from "./waitlist-locations";

// Every waitlist migration, so codes and wording added later count too.
const sql = Object.entries(
  import.meta.glob<string>("../../supabase/migrations/*waitlist*.sql", { query: "?raw", import: "default", eager: true }),
)
  .sort(([a], [b]) => a.localeCompare(b))
  .map(([, text]) => text)
  .join("\n");

const quoted = (text = "") => [...text.matchAll(/'((?:[^']|'')*)'/g)].map((match) => (match[1] ?? "").replaceAll("''", "'"));
const lastList = (pattern: string) => quoted([...sql.matchAll(new RegExp(`${pattern} \\(([^)]*)\\)`, "g"))].at(-1)?.[1]);
/** The values a signup's column may have, from its latest check. */
const allowed = (column: string) => lastList(`check \\(${column} in`);
/** The values join_waitlist accepts, from its latest version. */
const accepted = (column: string) => lastList(`p_${column} not in`);
const inserts = (table: string) =>
  [...sql.matchAll(new RegExp(`insert into private\\.${table} \\([^)]*\\) values([^;]*);`, "g"))].map((match) => match[1]);

// New choices reach the database first (docs/waitlist.md), so it may know some the form doesn't offer yet. The form
// may never offer one the database refuses.
describe("waitlist form and database", () => {
  it("agree on the states and cities the form offers", () => {
    const stateCodes = states.map((state) => state.value);
    expect(allowed("state_code")).toEqual(expect.arrayContaining(stateCodes));
    expect(accepted("state_code")).toEqual(expect.arrayContaining(stateCodes));
    const codes = inserts("waitlist_cities").flatMap(quoted);
    const saved = codes.flatMap((code, index) => (index % 2 === 0 ? [`${code} ${codes[index + 1]}`] : []));
    const offered = states.flatMap((state) => citiesIn(state.value).map((city) => `${state.value} ${city.value}`));
    expect(offered).not.toHaveLength(0);
    expect(saved).toEqual(expect.arrayContaining(offered));
  });

  it("agree on the phones and referral sources the form offers", () => {
    const phones = waitlist.platform.options.map((option) => option.value);
    expect(allowed("platform")).toEqual(expect.arrayContaining(phones));
    expect(accepted("platform")).toEqual(expect.arrayContaining(phones));
    const sources = waitlist.referral.options.map((option) => option.value);
    expect(allowed("referral_source")).toEqual(expect.arrayContaining(sources));
    expect(accepted("referral_source")).toEqual(expect.arrayContaining(sources));
  });

  // The database can accept a newer version before the website switches to it, so look up the website's own version.
  it("use the same age, consent wording and privacy date for the accepted version", () => {
    const notice = inserts("waitlist_notices").find((values) => quoted(values)[0] === waitlist.consentVersion);
    const [version, adult, consent, privacyDate] = quoted(notice);
    expect(version).toBe(waitlist.consentVersion);
    expect(adult).toBe(waitlist.adult.label);
    expect(consent).toBe(waitlist.consent.label);
    expect(privacyDate).toBe(waitlist.consentVersion);
    expect(notice).toMatch(/,\s*true\s*\)\s*$/i);
    expect(sql).not.toMatch(new RegExp(`accepted\\s*=\\s*false[^;]*'${waitlist.consentVersion}'`, "i"));
  });

  it("explains permanent bounces and the retention period after the last request", () => {
    const copy = openPrivacy.sections.flatMap((section) => section.body).join(" ");
    expect(copy).toContain("permanent bounce");
    expect(copy).toContain("14 days have passed since your last request");
  });
});
