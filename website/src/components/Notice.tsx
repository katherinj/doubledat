import { Footer } from "./Footer";
import { Header } from "./Header";

export type NoticeText = {
  title: string;
  updated: string;
  intro: string;
  sections: { title: string; body: string[] }[];
  contact: { title: string; body: string; email: string };
  linksTitle?: string;
  links?: { label: string; href: string }[];
};

/** The layout the legal pages share: a title, a date, sections, who to email, and links to read more. */
export function Notice({ text, year }: { text: NoticeText; year: number }) {
  return (
    <>
      <Header />
      <main className="notice">
        <h1>{text.title}</h1>
        <p>{text.updated}</p>
        <p>{text.intro}</p>
        {text.sections.map((section) => (
          <section key={section.title}>
            <h2>{section.title}</h2>
            {section.body.map((paragraph) => (
              <p key={paragraph}>{paragraph}</p>
            ))}
          </section>
        ))}
        <section>
          <h2>{text.contact.title}</h2>
          <p>
            {text.contact.body} <a href={`mailto:${text.contact.email}`}>{text.contact.email}</a>
          </p>
        </section>
        {text.links && (
          <section>
            <h2>{text.linksTitle}</h2>
            <ul>
              {text.links.map((link) => (
                <li key={link.href}>
                  <a href={link.href}>{link.label}</a>
                </li>
              ))}
            </ul>
          </section>
        )}
      </main>
      <Footer year={year} />
    </>
  );
}
