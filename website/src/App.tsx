import { Footer } from "./components/Footer";
import { LandingHeader } from "./components/Header";
import { Closing, Hero, Promises, Steps, Ticker, Where } from "./components/Sections";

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
        <Closing />
      </main>
      <Footer year={year} />
    </>
  );
}
