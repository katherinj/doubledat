import type { ReactNode } from "react";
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
      <a className="button button-yellow" href="#waitlist">
        {header.button}
      </a>
    </Header>
  );
}
