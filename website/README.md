# doubledat.co

The "coming soon" landing page: what Double Dat is and how it works, in big type and few words. React 19 + TypeScript, built with Vite into static files.

Colors, fonts and copy follow `docs/DD-UXD-001 Design Document.md`:

- design tokens in `src/styles/tokens.css` (sections 6–8 and 15); components use only these variables;
- every string in `src/content.ts`, in the voice from section 13.

Fonts (Fredoka, Nunito) are self-hosted through Fontsource, so visitors never load anything from Google. The only decoration is the logo's two circles. There is no sign-up form, no analytics and no cookies.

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

## Hosting (one-time setup, Cloudflare Pages)

1. In Cloudflare, Workers & Pages > Create > Pages > Connect to Git, and pick `katherinj/doubledat`.
2. Build settings:
   - Production branch: `main`
   - Root directory: `website`
   - Build command: `npm run build`
   - Build output directory: `dist`
   - Environment variable: `NODE_VERSION` = `24`
3. After the first deploy, Custom domains > add `doubledat.co` (and `www.doubledat.co` if you want it to redirect). If the domain's DNS is already on Cloudflare, the records are added for you.

Pull requests get preview URLs; merging to `main` publishes the site.

## Later

- `/.well-known/apple-app-site-association` and `/.well-known/assetlinks.json` in `public/` so invite links open the app (needs the Apple team ID and Android signing fingerprint).
- A waitlist needs somewhere to store emails and a privacy notice first.
