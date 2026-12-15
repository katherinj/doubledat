import { footer } from "../content";
import { Logo } from "./Logo";

export function Footer({ year }: { year: number }) {
  return (
    <footer className="footer">
      <Logo />
      <p>{footer.copyright(year)}</p>
    </footer>
  );
}
