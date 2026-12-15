import { closing, hero, promises, statement, steps } from "../content";
import { Pair } from "./Pair";

export function Hero() {
  return (
    <section className="hero" aria-labelledby="hero-title">
      <h1 id="hero-title">
        {hero.titleStart} <span className="pink-text">{hero.titleHighlight}</span>
      </h1>
      <p className="hero-subtitle">{hero.subtitle}</p>
      <Pair className="hero-pair" size={220} />
    </section>
  );
}

export function Statement() {
  return (
    <section className="band band-pink" aria-label="The idea">
      <div className="band-inner">
        <p className="statement">
          {statement.lineOne}
          <br />
          {statement.lineTwo}
        </p>
      </div>
    </section>
  );
}

export function Steps() {
  return (
    <section className="block" aria-labelledby="steps-title">
      <h2 id="steps-title" className="block-label">
        {steps.title}
      </h2>
      <ol className="steps">
        {steps.items.map((step, index) => (
          <li key={step.title} className="step">
            <span className="step-number" aria-hidden="true">
              {index + 1}
            </span>
            <div>
              <h3>{step.title}</h3>
              <p>{step.body}</p>
            </div>
          </li>
        ))}
      </ol>
    </section>
  );
}

export function Promises() {
  return (
    <section className="band band-blue" aria-labelledby="promises-title">
      <div className="band-inner">
        <h2 id="promises-title" className="promises-title">
          {promises.title}
        </h2>
        <ul className="promises">
          {promises.items.map((item) => (
            <li key={item}>
              <Pair className="promise-mark" size={28} />
              {item}
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}

export function Closing() {
  return (
    <section className="closing" aria-labelledby="closing-title">
      <h2 id="closing-title">{closing.title}</h2>
      <p>{closing.body}</p>
    </section>
  );
}
