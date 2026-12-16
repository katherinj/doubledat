import { footer } from "../content";
import { Logo } from "./Logo";

export function Footer({ year }: { year: number }) {
  return (
    <footer className="footer">
      <Logo />
      <a className="footer-link" href="/privacy/">
        {footer.privacy}
      </a>
      <p>{footer.copyright(year)}</p>
    </footer>
  );
}
