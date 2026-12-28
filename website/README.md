# doubledat.co

The "coming soon" landing page: what Double Dat is, how it works and where it launches, as sticker headlines on loud color bands. React 19 + TypeScript, built with Vite into static files.

The look follows the v3 sticker design (DD-DSS-003), which the app is moving to. Headings and the logo are drawn from letter outlines in `src/sticker-glyphs.json`, made by `tool/sticker_glyphs.py`, so letter holes stay filled and the font can't be swapped.

- Design tokens are in `src/styles/tokens.css`; components use only these variables.
- Every string is in `src/content.ts`.

Fonts (Fredoka, Nunito) are self-hosted through Fontsource, so the page never loads fonts from Google. The drawings are inline SVG in `src/components/Art.tsx`.

**The waitlist isn't open.** The form (`src/components/WaitlistForm.tsx`) is used in the hero and the closing section. Step 1 takes an email; step 2 asks for a state and a few optional answers. Unless the build opens it, it doesn't send or save anything, and says so when someone presses Save my spot.

- `src/waitlist-locations.ts` lists the states and cities. `src/waitlist-form.ts` checks the answers and builds the typed `WaitlistSubmission`.
- `src/waitlist-api.ts` sends signups to the `waitlist` Edge Function ([how the backend works](../docs/waitlist.md)), after `src/turnstile.ts` gets a Cloudflare Turnstile token. When the waitlist is open, Turnstile’s script starts loading after a valid email advances the form to step 2. Only pressing Save my spot with valid answers starts the check and requests a fresh token.
- `/waitlist/confirm/` confirms automatically and offers to share the public homepage after success. `/waitlist/leave/` still requires a button press. Both pages clear the private token from the address bar and skip analytics. See [the waitlist guide](../docs/waitlist.md) for the email scanner trade-off.

Two build variables control it. Both are public, so neither is a secret:

| Set at build time | Form | Confirm and leave pages | Privacy notice |
| --- | --- | --- | --- |
| Nothing (now) | Closed | Can't reach the server | Says the waitlist is closed |
| `VITE_WAITLIST_URL` | Closed | Work | Says the waitlist is closed |
| That and `VITE_TURNSTILE_SITE_KEY` | Open | Work | Covers the waitlist |

Set them only after everything in [Before opening](../docs/waitlist.md#before-opening) is done. To close the form later, remove `VITE_TURNSTILE_SITE_KEY` but keep `VITE_WAITLIST_URL`, so people can still leave the list. The notice would then say the waitlist is closed, so first update its closed version (`privacy` in `src/content.ts`) to cover the addresses you still hold.

## Search and sharing

- Title, description, share tags and structured data are in `index.html`. Keep them in step with `src/content.ts`.
- `public/` holds `robots.txt`, `sitemap.xml`, the icons and `share.png` (1200×630, shown in link previews).
- `npm run build` writes the page's HTML into `dist/index.html` (`src/prerender.tsx`), so crawlers that don't run JavaScript can read it. React then takes over the same HTML in the browser.

## Unknown addresses and errors

- **Unknown addresses go to the home page.** Cloudflare serves `index.html` for any address without a file (`not_found_handling` in `wrangler.jsonc`), and `src/home-address.ts` changes the address bar to `/`. Invite links under `/i/` will need their own page before they ship.
- **Technical difficulties page.** If the landing page crashes in the browser, `src/TroublePage.tsx` replaces it and offers a Try again button. The same page is built as `404.html`, a backup for hosts or settings that don't send unknown addresses home. It can't show when the visitor is offline or Cloudflare itself is down, because nothing from this site reaches them.

## Google Analytics

`src/analytics.ts` loads Google Analytics 4 when the build has `VITE_GA_MEASUREMENT_ID`. Without it, nothing loads from Google and there are no cookies; that is the case locally, in tests and in CI.

With it, analytics runs for every visitor from the first page view and sets `_ga` cookies. There is no consent banner. Advertising storage, ad personalization and Google signals are off, and the code sends no personal data.

The privacy notice at `/privacy/` (text in `src/content.ts`) describes this, as Google's terms (section 7) require. That page doesn't load analytics. Update the notice and its date whenever what we collect changes.

The terms at `/terms/` and the cookies policy at `/cookies/` (text in `src/legal.ts`) also cover the app, whose Welcome screen links to all three pages. They're drafts: have a lawyer review them before launch.

**Before setting the ID:**

- Make sure `privacy@doubledat.co`, the contact address in the notice, receives mail.
- Decide about consent again. The same terms require it where the law asks for it, which generally includes EU and UK visitors.

To turn it on:

1. In [Google Analytics](https://analytics.google.com): Admin > Create > Account, then Create > Property. Under Data collection and modification > Data streams, choose Add stream > Web and enter `https://doubledat.co`. Copy the Measurement ID (`G-...`) from Stream details. Google's install snippet may show a `GTM-...` ID instead; the site ignores that one, so use the `G-...` ID.
2. In Cloudflare: Workers & Pages > `doubledat` > Settings > Build > Build variables and secrets. Add `VITE_GA_MEASUREMENT_ID` with that ID. A runtime variable (Settings > Variables and Secrets) does not work, because the ID is read while building.
3. Retry the latest build or push to `main`. The ID only takes effect in a new build.

The ID is public (it's in the page), so it isn't a secret. Don't commit it anyway: forks and local builds would count as visits.

## Run it

Needs Node 24 (`website/.nvmrc`).

```bash
cd website
nvm use
npm ci
npm run dev
```

| Command | Does |
| --- | --- |
| `npm run dev` | Local server with hot reload |
| `npm run typecheck` | TypeScript, no output |
| `npm test` | Vitest + Testing Library |
| `npm run build` | Type check, then the static site in `dist/` |
| `npm run preview` | Serves `dist/` |

CI runs `.github/workflows/website.yml` for changes under `website/`; the app's CI skips changes that touch only the website.

## Hosting (one-time setup, Cloudflare Workers)

`wrangler.jsonc` tells Cloudflare to serve `dist` as static files from the `doubledat` Worker.

1. In Cloudflare, Workers & Pages > `doubledat` > Settings > Build, connected to `katherinj/doubledat`:
   - Production branch: `main`
   - Root directory: `website` (the repo root has no `package.json`, so the build fails without this)
   - Build command: `npm run build`
   - Deploy command: `npx wrangler deploy`
2. After the first deploy, Settings > Domains & Routes > Add > Custom domain: `doubledat.co`. The domain's DNS must be on Cloudflare; remove old parking records for the same name first.

Merging to `main` publishes the site.

## Later

- `/.well-known/apple-app-site-association` and `/.well-known/assetlinks.json` in `public/` so invite links open the app (needs the Apple team ID and Android signing fingerprint).
- Opening the waitlist: see [Before opening](../docs/waitlist.md#before-opening).
