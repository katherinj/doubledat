import { Notice } from "./components/Notice";
import { openPrivacy, privacy as closedPrivacy } from "./content";

export function PrivacyPage({ year, waitlistOpen = false }: { year: number; waitlistOpen?: boolean }) {
  return <Notice text={waitlistOpen ? openPrivacy : closedPrivacy} year={year} />;
}
