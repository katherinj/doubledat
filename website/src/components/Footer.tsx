import { footer } from "../content";
import { Logo } from "./Logo";

export function Footer({ year }: { year: number }) {
  return (
    <footer className="footer">
      <div className="inner footer-inner">
        <Logo />
        <div className="footer-links">
          {footer.links.map((link) => (
            <a key={link.href} href={link.href}>
              {link.label}
            </a>
          ))}
        </div>
        <p>{footer.copyright(year)}</p>
      </div>
    </footer>
  );
}
