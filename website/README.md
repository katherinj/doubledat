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
- A waitlist needs somewhere to store emails and a privacy notice first.
