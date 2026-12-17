import { Component, type ReactNode } from "react";
import { Envelope } from "./components/Art";
import { Footer } from "./components/Footer";
import { Header } from "./components/Header";
import { Sticker } from "./components/Sticker";
import { trouble } from "./content";

/** Shown instead of the landing page when it crashes in the browser, and as the backup 404.html. */
export function TroublePage({ year }: { year: number }) {
  return (
    <>
      <Header />
      <main className="band band-blue trouble">
        <div className="inner closing">
          <div>
            <h1 className="title">
              <Sticker lines={trouble.title} />
            </h1>
            <p className="closing-text">{trouble.body}</p>
            <div className="trouble-actions">
              {/* An empty link reloads the current address. */}
              <a className="button" href="">
                {trouble.retry}
              </a>
              <a className="button button-yellow" href="/">
                {trouble.home}
              </a>
            </div>
          </div>
          <Envelope className="closing-envelope" />
        </div>
      </main>
      <Footer year={year} />
    </>
  );
}

/** Swaps in the trouble page when the page crashes; without it, the visitor sees a blank page. */
export class TroubleBoundary extends Component<{ year: number; children: ReactNode }, { failed: boolean }> {
  override state = { failed: false };

  static getDerivedStateFromError() {
    return { failed: true };
  }

  override render() {
    return this.state.failed ? <TroublePage year={this.props.year} /> : this.props.children;
  }
}
