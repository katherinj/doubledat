import { Footer } from "./components/Footer";
import { Logo } from "./components/Logo";
import { privacy } from "./content";

export function PrivacyPage({ year }: { year: number }) {
  return (
    <>
      <header className="header">
        <a className="home-link" href="/" aria-label={privacy.homeLabel}>
          <Logo />
        </a>
      </header>
      <main className="notice">
        <h1>{privacy.title}</h1>
        <p>{privacy.updated}</p>
        <p>{privacy.intro}</p>
        {privacy.sections.map((section) => (
          <section key={section.title}>
            <h2>{section.title}</h2>
            {section.body.map((text) => (
              <p key={text}>{text}</p>
            ))}
          </section>
        ))}
        <section>
          <h2>{privacy.contact.title}</h2>
          <p>
            {privacy.contact.body} <a href={`mailto:${privacy.contact.email}`}>{privacy.contact.email}</a>
          </p>
        </section>
        <section>
          <h2>{privacy.linksTitle}</h2>
          <ul>
            {privacy.links.map((link) => (
              <li key={link.href}>
                <a href={link.href}>{link.label}</a>
              </li>
            ))}
          </ul>
        </section>
      </main>
      <Footer year={year} />
    </>
  );
}
