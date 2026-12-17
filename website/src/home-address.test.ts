import wrangler from "../wrangler.jsonc?raw";
import { showHomeAddress } from "./home-address";

const address = () => window.location.pathname + window.location.search + window.location.hash;

describe("unknown addresses", () => {
  afterEach(() => window.history.replaceState(null, "", "/"));

  it("get the home page from Cloudflare", () => {
    expect(wrangler).toContain('"not_found_handling": "single-page-application"');
  });

  it("show the home address, keeping campaign tags and section links", () => {
    window.history.replaceState(null, "", "/some/random/page?utm_source=card#waitlist");
    showHomeAddress();
    expect(address()).toBe("/?utm_source=card#waitlist");
  });

  it("leave the home page's own address alone", () => {
    window.history.replaceState(null, "", "/#where");
    showHomeAddress();
    expect(address()).toBe("/#where");
  });
});
