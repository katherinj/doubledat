import { Footer } from "./components/Footer";
import { Logo } from "./components/Logo";
import { Closing, Hero, Promises, Statement, Steps } from "./components/Sections";
import { header } from "./content";

export function App({ year = new Date().getFullYear() }: { year?: number }) {
  return (
    <>
      <header className="header">
        <Logo />
        <span className="header-status">{header.status}</span>
      </header>
      <main>
        <Hero />
        <Statement />
        <Steps />
        <Promises />
        <Closing />
      </main>
      <Footer year={year} />
    </>
  );
}
