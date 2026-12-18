import { footer } from "../content";
import { Logo } from "./Logo";

const icons = {
  Instagram: (
    <>
      <rect x="2.5" y="2.5" width="19" height="19" rx="5.5" fill="none" stroke="currentColor" strokeWidth="2.2" />
      <circle cx="12" cy="12" r="4.5" fill="none" stroke="currentColor" strokeWidth="2.2" />
      <circle cx="18" cy="6" r="1.3" />
    </>
  ),
  Facebook: (
    <path d="M12 1a11 11 0 0 0-1.8 21.85v-7.8H7.4V12h2.8V9.6c0-2.8 1.7-4.4 4.2-4.4 1.2 0 2.5.2 2.5.2v2.8h-1.5c-1.4 0-1.8.8-1.8 1.7V12h3.2l-.5 3.05h-2.7v7.83A11 11 0 0 0 12 1Z" />
  ),
  Threads: (
    <path
      d="M20.4 8C19.3 3.9 16.5 2 12 2 6.2 2 3.5 5.7 3.5 12S6.3 22 12 22c5.1 0 8.5-2.6 8.5-6.3 0-3.1-3.1-5-7.5-5-3 0-4.8 1.3-4.8 3.3 0 1.7 1.4 2.8 3.4 2.8 3.2 0 4.3-2.6 4.3-5.5 0-3.1-1.3-5-4-5-1.7 0-2.9.7-3.7 1.9"
      fill="none" stroke="currentColor" strokeWidth="2" />
  ),
  TikTok: (
    <path d="M14 2h3.5c.3 3 2 4.9 5 5.2v3.6a9 9 0 0 1-5-1.6v7A6.8 6.8 0 1 1 9.8 9.4v3.7a3.2 3.2 0 1 0 4.2 3Z" />
  ),
};

export function Footer({ year }: { year: number }) {
  return (
    <footer className="footer">
      <div className="inner footer-inner">
        <Logo />
        <nav className="footer-socials" aria-label="Social media">
          {footer.socials.map(({ label, href }) => (
            <a key={href} href={href} aria-label={label} title={label} rel="noreferrer">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                {icons[label]}
              </svg>
            </a>
          ))}
        </nav>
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
