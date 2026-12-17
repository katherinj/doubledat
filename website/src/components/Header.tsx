import type { MouseEvent, ReactNode } from "react";
import { header } from "../content";
import { Logo } from "./Logo";

export function Header({ children }: { children?: ReactNode }) {
  return (
    <header className="header">
      <div className="inner header-inner">
        <a className="home-link" href="/" aria-label={header.homeLabel}>
          <Logo />
        </a>
        {children}
      </div>
    </header>
  );
}

/** Scrolls to the waitlist and puts the cursor in its first field. Following the link itself would drop the focus. */
function goToWaitlist(event: MouseEvent<HTMLAnchorElement>) {
  const section = document.querySelector(event.currentTarget.hash);
  const field = section?.querySelector<HTMLElement>("form input, form select");
  if (!section || !field || event.metaKey || event.ctrlKey || event.shiftKey) return;
  event.preventDefault();
  section.scrollIntoView();
  field.focus({ preventScroll: true });
}

export function LandingHeader() {
  return (
    <Header>
      <nav className="nav" aria-label={header.navLabel}>
        {header.links.map((link) => (
          <a key={link.href} href={link.href}>
            {link.label}
          </a>
        ))}
      </nav>
      <a className="button button-yellow" href="#waitlist" onClick={goToWaitlist}>
        {header.button}
      </a>
    </Header>
  );
}
