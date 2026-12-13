# Double Dat

**Bring a friend. Meet another duo. Go on a double date.**

Double Dat is a mobile dating app (iOS and Android) for pairs of friends. You team up with a friend to form a **duo**, match with another duo, and plan a double date together. It works for any mix of genders and orientations, and a **group hang** option covers platonic nights out.

> Status: design and planning. The UX spec and backend design are written; app code has not started yet.

## How it works

1. **Make your profile once.** Photos, pronouns, gender identity, who you date and the age range you're looking for. Orientation is optional and never shown to others.
2. **Invite a friend to form a duo.** You can be in up to 3 active duos, each with a different friend.
3. **Discover other duos.** You only see duos where at least one way of pairing the four of you works for everyone, by gender interest and age range. The app never says who is "paired" with whom.
4. **Like, with a veto.** Either friend can like a duo. The other friend has 24 hours to veto. It becomes a match only when the other duo likes you back.
5. **Chat and plan.** All four people share one group chat to pick an idea, a time and a budget.

## The color unlock

The app starts **white**. Each duo you create unlocks the color you pick for it: pink, blue, mint, peach, lavender or butter. Your app background can be white or any color you've unlocked. When two duos match, their group chat uses the average of the two duo colors (pink + blue makes "Cotton candy").

Color is a reward for bringing friends, never a paywall.

## Design

- Baby-shower pastels on white, navy (`#2B2D42`) text and buttons
- Fredoka for headings and buttons, Nunito for body text
- Rounded shapes, no emoji in the UI
- Inclusive copy: "you two", "your friend", "duo"; nothing assumes a man and a woman
- WCAG 2.2 AA accessibility

## Tech stack

| Layer | Choice |
| --- | --- |
| App | Flutter 3 (iOS + Android), Riverpod, go_router, freezed |
| Backend | Supabase: Postgres 15 + PostGIS, Auth (Apple, Google, email OTP), Realtime, Storage, Edge Functions (TypeScript/Deno) |
| Security | Row level security on every table, sensitive fields in a private schema, cross-user writes only through checked RPCs |
| Services | FCM/APNs push, photo moderation, selfie/age verification, RevenueCat, Postmark, Sentry, PostHog |
| Testing | Flutter unit and widget tests, pgTAP for database rules, Patrol for end-to-end |

## Repository layout

| Path | Contents |
| --- | --- |
| [`docs/DD-UXD-001 Design Document.md`](docs/DD-UXD-001%20Design%20Document.md) | UX/UI spec: requirements, user flow, screens D01–D16, color system, type, components, accessibility, copy |
| [`docs/DD-TDD-001 Backend and Security Design.md`](docs/DD-TDD-001%20Backend%20and%20Security%20Design.md) | Technical design: Supabase architecture, schema, RLS, like/veto/match flow, threat model, privacy, CI/CD |
| [`design/canvas/`](design/canvas/) | Screen mockups (`v2-duos/`, `v1-couples/`) and the design system boards. These are reference markup and won't render directly in a browser. |
| [`CLAUDE.md`](CLAUDE.md) | Project context and code generation rules |

The docs are the source of truth. If a mockup and a doc disagree, the doc wins.

## Roadmap

1. Supabase setup, core schema (profiles, duos, invites, colors), RLS and auth
2. Profile setup, photo upload and moderation, invite links, color unlock and background picker
3. Discover with compatibility rules, likes, veto inbox, matches
4. Group chat, push notifications, report/block, leave duo, account deletion and export
5. Verification, app integrity checks, rate limits, monitoring
6. Date planning, subscriptions, security review, TestFlight beta

The MVP skips planning, subscriptions and the date recap.

## Later

Couples mode (couples meeting couples as friends) was the original concept and may return as a separate mode.
