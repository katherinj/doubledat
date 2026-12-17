import { closing, faq, hero, mix, promises, steps, ticker, where } from "../content";
import { waitlistSender } from "../waitlist-api";
import { Check, Envelope, Heart, Pin, Spark, Star } from "./Art";
import { Phone } from "./Phone";
import { ShareButton } from "./ShareButton";
import { Sticker } from "./Sticker";
import { WaitlistForm } from "./WaitlistForm";

const sendWaitlist = waitlistSender(import.meta.env);

export function Hero() {
  return (
    <section className="band band-blue hero" aria-labelledby="hero-title">
      <Spark color="cream" top="32px" left="4.5%" />
      <Spark color="yellow" top="72%" left="48.5%" />
      <div className="inner hero-inner">
        <div>
          <p className="pill hero-date">{hero.date}</p>
          <h1 id="hero-title">
            <Sticker lines={hero.title} />
          </h1>
          <p className="hero-subtitle">{hero.subtitle}</p>
          <WaitlistForm send={sendWaitlist} />
          <ShareButton color="yellow" />
          <p className="hero-where">
            <Pin />
            {where.states}
          </p>
        </div>
        <Phone />
      </div>
    </section>
  );
}

/** Repeats the page's own lines, so screen readers skip it. */
export function Ticker() {
  return (
    <div className="ticker" aria-hidden="true">
      <div className="ticker-track">
        {[0, 1, 2, 3, 4].flatMap((round) =>
          ticker.map((line) => (
            <span key={`${round}-${line}`} style={{ display: "contents" }}>
              {line}
              <Star />
            </span>
          )),
        )}
      </div>
    </div>
  );
}

/** Friends in the same duo share a color. */
function Friend({ initial, duo }: { initial: string; duo: "pink" | "blue" }) {
  return <span className={`round friend friend-${duo}`}>{initial}</span>;
}

const stepArt = [
  <span key="two" className="friends-two">
    <Friend initial="K" duo="pink" />
    <Friend initial="M" duo="pink" />
  </span>,
  <span key="like" style={{ display: "contents" }}>
    <span className="round round-heart">
      <Heart color="pink" />
    </span>
    <span className="pill">{steps.veto}</span>
  </span>,
  <span key="four" className="friends-four">
    <Friend initial="K" duo="pink" />
    <Friend initial="M" duo="pink" />
    <Friend initial="A" duo="blue" />
    <Friend initial="J" duo="blue" />
  </span>,
];

export function Steps() {
  return (
    <section id="how-it-works" className="band" aria-labelledby="steps-title">
      <div className="inner">
        <h2 id="steps-title" className="title">
          <Sticker lines={[steps.title]} />
        </h2>
        <ol className="steps">
          {steps.items.map((step, index) => (
            <li key={step.title} className="step">
              <span className="round step-number" aria-hidden="true">
                {index + 1}
              </span>
              <div className="step-art" aria-hidden="true">
                {stepArt[index]}
              </div>
              <h3>{step.title}</h3>
              <p>{step.body}</p>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}

export function Promises() {
  return (
    <section id="why-duos" className="band band-pink" aria-labelledby="promises-title">
      <Spark color="coral" top="40px" right="2%" />
      <div className="inner why">
        <h2 id="promises-title" className="title">
          <Sticker className="sticker-blue" lines={promises.title} />
        </h2>
        <ul className="promises">
          {promises.items.map((item) => (
            <li key={item}>
              <span className="round check">
                <Check />
              </span>
              {item}
            </li>
          ))}
        </ul>
        <div className="mix">
          <p className="mix-label">{mix.label}</p>
          <div className="mix-sum" aria-hidden="true">
            <span className="dot" />+<span className="dot dot-yellow" />=<span className="dot dot-coral" />
          </div>
          <h3>{mix.name}</h3>
          <p>{mix.body}</p>
        </div>
      </div>
    </section>
  );
}

export function Where() {
  return (
    <section id="where" className="band band-blue" aria-labelledby="where-title">
      <Spark color="cream" top="60px" left="2%" />
      <Spark color="yellow" top="90px" right="2.5%" />
      <div className="inner where">
        <h2 id="where-title" className="title">
          <Sticker lines={[where.title]} />
        </h2>
        <p>{where.body}</p>
        <div className="ticket">
          <div className="ticket-main">
            <p className="ticket-admit">{where.admit}</p>
            <p className="ticket-states">{where.states}</p>
            <p>{where.start}</p>
          </div>
          <div className="ticket-stub" aria-hidden="true">
            <p className="ticket-sum">{where.stub}</p>
            <p>{where.number}</p>
          </div>
        </div>
      </div>
    </section>
  );
}

export function Faq() {
  return (
    <section id="faq" className="band" aria-labelledby="faq-title">
      <div className="inner">
        <h2 id="faq-title" className="title">
          <Sticker lines={[faq.title]} />
        </h2>
        <ul className="faq">
          {faq.items.map((item) => (
            <li key={item.question}>
              <h3>{item.question}</h3>
              <p>{item.answer}</p>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}

export function Closing() {
  return (
    <section id="waitlist" className="band band-yellow" aria-labelledby="closing-title">
      <div className="inner closing">
        <div>
          <h2 id="closing-title" className="title">
            <Sticker className="sticker-cream" lines={[closing.title]} />
          </h2>
          <p className="closing-text">{closing.body}</p>
          <WaitlistForm send={sendWaitlist} />
          <ShareButton color="blue" />
        </div>
        <Envelope className="closing-envelope" />
      </div>
    </section>
  );
}
