# Double Dat — project context for Claude Code

This folder holds the design and planning work for **Double Dat**, done in a claude.ai chat before any code existed. Read this file first, then the two docs in `docs/`. The docs are the source of truth; if a canvas file and a doc disagree, the doc wins.

## The product (current direction: v2 "Duos")

- **Two friends form a duo and match with another duo to go on a double date.** Any mix of genders and orientations. A "group hang" option covers platonic nights out.
- **One personal profile per person** (photos, pronouns, gender identity, who they date, age range). A person can be in **up to 3 active duos**, each with a different friend.
- **Matching rule:** show duo B to duo A only if at least one way of pairing the four people (a1–b1 & a2–b2, or a1–b2 & a2–b1) is mutually compatible on gender interest and age range. Never tell users who is "paired" with whom. Duos that both allow group hangs skip the check.
- **Like + veto:** either friend can like for the duo; the other friend has a **24-hour veto window**. A like becomes a match only when the other duo also likes back.
- **Color unlock mechanic:** the app starts **white** (navy `#2B2D42` buttons). Creating a duo unlocks the color picked for it (pink, blue, mint, peach, lavender, butter). The user's app background can be White or any unlocked color. When two duos match, their group chat uses the **average of the two duo colors**, and that **mix unlocks as a background for all four people** (if the duos' colors differ). All 15 mixes have fixed names and hex values in design doc section 6.4 (pink + blue = `#DCD3E9`, "Cotton candy"); names come from that table (the `public.colors` reference table in code), never generated. Up to 22 backgrounds: White, 6 duo colors, 15 mixes. Colors and mixes stay unlocked after an unmatch or a dissolved duo.
- Look: baby-shower pastels on white, Fredoka (headings/buttons) + Nunito (body), rounded, no emoji in UI.
- v1 was "couples meeting couples as friends." That is now a possible later mode, not the main product.

## Documents

| File | What it is |
| --- | --- |
| `docs/DD-UXD-001 Design Document.md` | UX/UI spec v2.1: requirements, user stories, flow, screens D01–D16, color system incl. unlock rules, type, spacing, components, motion, accessibility (WCAG 2.2 AA), copy, Flutter/CSS tokens |
| `docs/DD-TDD-001 Backend and Security Design.md` | Technical design v1.2: Supabase architecture, schema SQL, RLS policies, RPCs and Edge Functions, like/veto/match flow, STRIDE threat model, privacy, CI/CD, cost, build order |

Diagrams in the docs were interactive widgets and appear as placeholders in these markdown exports; the live versions are at the links below.

Live versions (claude.ai, owner access):
- Design doc: https://claude.ai/artifact/4fQBbShmK3gcFCakW4iR52
- Backend doc: https://claude.ai/artifact/JTYRJxcbx1Udb9e5YhEQGS
- Design canvas (all screens, clickable): https://claude.ai/artifact/32QhCMBQjC3fus23NcjXsa

## Design files (`design/canvas/`)

`.dc.html` files are screen mockups from the claude.ai design canvas. They need that canvas's runtime (`support.js`, not included), so they **won't render if opened directly in a browser**. Read them as reference markup: every color, size, radius, spacing value and string is in the inline styles and text.

- `v2-duos/` — designed duo screens: D01 Welcome, D02 Your profile, D03 Make a duo, D04 Color unlocked, D05 Your duos, D06 Discover (duo switcher), D07 Inbox + veto, D08 Match, D15 App background.
- `v1-couples/` — couples-era screens to **adapt** for duos: S09 → D09 Group chat, S10 → D10 Plan, S12 → D11 Duo profile, S13 → D12 Report/block, S14 → D13 Notifications, S15 → D14 Me & settings, S16 → D16 Date recap. Also S01 (the welcome layout D01 is based on) and S07/S11 for reference.
- `design-system/` — style guide and component library boards.
- `canvas.json` — the canvas layout/index.

## Tech decisions (see backend doc for the why)

- **App:** Flutter 3 (iOS + Android), Riverpod, `supabase_flutter`, `flutter_secure_storage`.
- **Backend:** Supabase — Postgres 15 + PostGIS + pg_cron + pgcrypto, Auth (Apple, Google, email OTP), Realtime, Storage (private buckets, signed URLs), Edge Functions (TypeScript/Deno). No custom server in v1.
- **Security model:** RLS enabled and forced on every `public` table; sensitive fields (birthdate, orientation, exact location) in a `private` schema; all multi-row or cross-user writes through `security definer` RPCs with `search_path = ''`; no direct inserts on duos/likes/matches/colors/entitlements.
- **Other services:** FCM/APNs push (outbox pattern), photo moderation API, selfie/age verification (Persona or Veriff, undecided), RevenueCat, Postmark, Sentry, PostHog.
- **Tooling:** GitHub + GitHub Actions, Supabase CLI migrations, pgTAP tests for every RLS policy and RPC guard, Patrol for Flutter E2E, Fastlane for builds.

## Open decisions

- Verification at sign-up vs at first like.
- Verification vendor (Persona vs Veriff).
- Does a dissolved duo's color stay unlocked? (Docs assume yes.)
- Should a block or report soon after a match revoke the mix it unlocked? (Docs say no.)
- Keep or retune the two near-gray mixes, Rose quartz (pink + mint) and Morning mist (blue + peach)?
- Group-hang matching: both duos opt in (current SQL) or either?
- Subscription billed to one friend vs split.
- Final name "Double Dat" vs "Double Date" — trademark check needed (a competitor called "Doubble" exists).

## Suggested build order (from the backend doc)

1. Supabase projects (local, staging, prod), migrations for profiles/duos/invites/colors, RLS + pgTAP, auth.
2. Profile setup, photo upload + moderation, invite links, color unlock + background picker.
3. Discover RPC with compatibility rules, likes, veto inbox, pg_cron job, matches.
4. Chat, push outbox, report/block, leave duo, account deletion + export.
5. Verification, App Attest / Play Integrity, rate limits, Sentry/PostHog.
6. Planning screen, RevenueCat, security review, TestFlight beta.

MVP cut for a faster first submission: skip planning, subscriptions and date recap.

## Code generation rules

Follow these on every task. If a rule conflicts with a direct instruction from me, ask before breaking it.

### How to work

1. **Understand first.** Before writing code, read the relevant section of the docs and the files you'll touch. Restate the goal and list the files you plan to change. For anything bigger than one file, show a short plan and wait for my OK.
2. **Small, reviewable changes.** One feature or fix per change. Don't refactor unrelated code in the same change; mention it as a follow-up instead.
3. **Match what exists.** Follow the existing folder structure, naming and patterns before inventing new ones. Check `pubspec.yaml` / migrations before adding a dependency or table.
4. **No guessing.** If a requirement, API or package behavior is unclear, check the docs/code or ask. Never invent package APIs, Supabase features or config keys; verify versions in `pubspec.yaml`.
5. **Finish the loop.** After changing code, run the formatter, analyzer and relevant tests, fix what fails, then summarize what changed, how you verified it, and anything left undone.
6. **Never leave placeholders** (`TODO: implement`, fake data, commented-out code) unless I ask for a stub; if something can't be finished, say so explicitly.

### Definition of done

A change is done only when all of these pass:

- `dart format .` and `flutter analyze` with zero warnings
- `flutter test` (unit + widget tests for the change)
- For database changes: `supabase db reset` applies cleanly, `supabase test db` (pgTAP) passes, `supabase db lint` is clean
- For Edge Functions: `deno fmt`, `deno lint`, `deno check`, and tests pass
- New behavior has tests; bug fixes include a test that failed before the fix
- No secrets, keys or real personal data in the diff

### Flutter / Dart

- Latest stable Flutter and Dart 3 with sound null safety. No `!` null assertions unless the value is proven non-null; prefer pattern matching and early returns.
- Feature-first folders: `lib/features/<feature>/{data,domain,presentation}`, shared code in `lib/core/` (theme, router, widgets, utils).
- State management: **Riverpod** (code-gen `@riverpod` providers). UI widgets don't call Supabase directly; they go through a repository in `data/`.
- Immutable models with `freezed` + `json_serializable`. Map database rows to models in one place.
- Navigation with `go_router`; route names as constants.
- **Design tokens only:** all colors, text styles, spacing and radii come from `lib/core/theme/` (values from the design doc, section 6–8 and 15). Never hard-code a hex color, font size or padding in a widget.
- Small widgets: split anything over ~150 lines; use `const` constructors wherever possible.
- Every screen handles **loading, empty, error and success** states (see the States column in the screen table).
- Accessibility is required, not optional: semantic labels on icon buttons, 44×44 minimum touch targets, support text scaling to 200%, respect Reduce Motion.
- User-facing strings go in one place (ARB / `l10n`), written in the inclusive voice from the design doc.
- Errors: catch at the repository boundary, convert to typed failures, show friendly messages; never show raw exceptions or database errors to users.

### Supabase / SQL

- **Every schema change is a new migration file** in `supabase/migrations/`. Never edit an old migration; never change the production database by hand.
- Every new `public` table: `enable` + `force` row level security in the same migration, plus explicit policies, plus pgTAP tests proving a stranger, a duo partner and a match member each see exactly what they should.
- Sensitive data (birthdate, orientation, exact location, reports, device tokens) lives in the `private` schema only.
- Writes that touch more than one row or another user go through RPC functions: `security definer`, `set search_path = ''`, check `auth.uid()` membership explicitly, validate every argument, `grant execute` to `authenticated` only.
- Use constraints (`check`, `unique`, foreign keys) to enforce rules in the database, not only in the app. Add indexes for every foreign key and every column used in a frequent `where`/`order by`.
- Fully qualify names (`public.duos`, `private.profile_sensitive`). Use `timestamptz`, `uuid` primary keys, snake_case.
- Migrations must be safe to run on live data: add nullable → backfill → enforce; no destructive change in the same release that stops using a column.

### Edge Functions (TypeScript / Deno)

- Strict TypeScript, no `any`. Validate every input with Zod.
- Verify the caller's JWT or the webhook signature **first**; reject everything else.
- Make webhooks idempotent (store event IDs). Return generic error messages; log details to Sentry without personal data.
- Secrets only from `Deno.env`; never log tokens, emails, message bodies, locations or orientation.

### Security and privacy (non-negotiable)

- Assume the client is hostile: anything the app sends can be forged. All authorization lives in RLS and RPC checks.
- Never put the service-role key or any vendor secret in the Flutter app, in source files, or in logs. Use `.env` (gitignored) locally and Supabase/GitHub secrets elsewhere.
- Never send orientation, exact location or message bodies to analytics, crash reports or push notification text.
- Distance shown to users is rounded to whole miles; location stored rounded to ~100 m.
- Photos: strip EXIF before upload; private buckets; signed URLs with short expiry.
- Check new code against the threat model (backend doc, section 11) and say which threats a change touches.

### Testing

- Test pyramid: many unit tests (models, repositories, pure logic like color mixing and compatibility), widget tests for each screen state, a few Patrol end-to-end tests for the main flow.
- Database logic (compatibility, veto timer, match creation, color unlocks, rate limits) is tested in pgTAP, not only from the app.
- Tests are deterministic: no real network, fixed clocks for time-based logic (veto deadlines), seeded fake users.
- Name tests by behavior: `'partner can veto within 24 hours'`, not `'test1'`.

### Git

- Branch per change (`feat/duo-invites`, `fix/veto-deadline`). Conventional commit messages (`feat:`, `fix:`, `test:`, `chore:`, `docs:`).
- Commit only when I ask. Never commit `.env`, keys, `google-services.json`/`GoogleService-Info.plist` with secrets, or build output.

### Don'ts

- Don't add a dependency without saying why and checking it's maintained.
- Don't silence analyzer warnings or skip tests to make something pass.
- Don't change the docs' product rules (matching, veto, colors, limits) in code; if a rule seems wrong, raise it.
- Don't generate large amounts of code in one go: build in slices that run and pass tests at each step.

## Working notes

- The founder is a software engineer (Flutter, React, Java/Spring Boot, Oracle SQL, Cucumber/Playwright testing) building this part-time. Prefer managed services and simple, testable code over clever infrastructure.
- Keep copy inclusive: "you two", "your friend", "duo"; never assume a man + woman pairing.
- Don't put real user data in staging; never commit keys (use `.env` + gitignore, Supabase secrets, GitHub secrets).
