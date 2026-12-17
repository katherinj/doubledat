import { Footer } from "./components/Footer";
import { LandingHeader } from "./components/Header";
import { Closing, Faq, Hero, Promises, Steps, Ticker, Where } from "./components/Sections";

export function App({ year = new Date().getFullYear() }: { year?: number }) {
  return (
    <>
      <LandingHeader />
      <main>
        <Hero />
        <Ticker />
        <Steps />
        <Promises />
        <Where />
        <Faq />
        <Closing />
      </main>
      <Footer year={year} />
    </>
  );
}
