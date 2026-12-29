# Double Dat — Backend Infrastructure & Security Design

Dec 13, 2026 · @Katherin

| Field | Value |
| --- | --- |
| Document ID | DD-TDD-001 |
| Document type | Technical design document (backend and security) |
| Version | 1.19 |
| Status | Draft, in review |
| Owner | Katherin, founding engineer |
| Reviewers | Security reviewer (to be named), mobile engineer (to be named) |
| Classification | Internal, confidential |
| Related documents | [DD-UXD-001 Design Document](https://claude.ai/artifact/4fQBbShmK3gcFCakW4iR52) · [Design canvas](https://claude.ai/artifact/32QhCMBQjC3fus23NcjXsa) |

**Revision history**

| Version | Date | Author | Changes |
| --- | --- | --- | --- |
| 1.19 | 2026-12-29 | Katherin | Deleting an account frees its email at once, except for people who are hidden or under an open report, who wait for the nightly job (sections 10 to 12, threats T-06, T-09 and T-13) |
| 1.18 | 2026-12-29 | Katherin | Deleting an account asks the person to type "delete" instead of an email code, and can save an anonymous reason (sections 10 to 12, threat T-06) |
| 1.17 | 2026-12-29 | Katherin | Accounts have a password, set right after the email code (section 10, threat T-06) |
| 1.16 | 2026-12-28 | Katherin | Profile setup (DD-UXD-001 section 5.1): new profile answers, `set_up_profile`, `edit_profile` and `my_profile`; 6 photos per person. Gender, who someone wants to meet and their age range can no longer be read by partners or matches (threat T-02). `discover_duos` can look one distance step farther. Email codes last 10 minutes. The phone's own map service turns a city into a location |
| 1.15 | 2026-12-18 | Katherin | Distance in Discover: `update_location`, `clear_location`, `set_max_distance` (5, 10, 25, 50 or 100 miles; 25 by default) and `my_discovery_settings`. `discover_duos` needs the caller's location and shows only duos within their distance; `complete_profile` no longer takes a location. The app asks for approximate location only |
| 1.14 | 2026-12-17 | Katherin | Production releases: a `v*` tag on `main` reruns the tests, waits for approval, then applies migrations and deploys the waitlist functions (`docs/production.md`); threat T-19 |
| 1.13 | 2026-12-17 | Katherin | Website waitlist: the three functions deploy to staging, with a script that checks the per-network limit there (`docs/staging.md`) |
| 1.12 | 2026-12-17 | Katherin | Website waitlist, parts 1 to 4: private signup, consent, city and notice tables, `join_waitlist` for the server only, daily deletion, the public `waitlist` Edge Function with a bot check and per-network limits, confirmation emails (`waitlist-dispatch`) with confirm and leave links, bounce reports (`waitlist-postmark`), and the website's form and link pages. The form is closed and none of the functions is deployed yet (`docs/waitlist.md`); threats T-15 to T-18 |
| 1.11 | 2026-12-15 | Katherin | Moderation, part 3: a filter for slurs and explicit terms on first names, bios, cities, custom labels and duo names, checked by triggers on save |
| 1.10 | 2026-12-15 | Katherin | Moderation, part 2: `report-alert` emails the safety team about new reports through Postmark, with the report ID and reason only |
| 1.9 | 2026-12-15 | Katherin | Moderation, part 1: an under-18 report reason; one under-18 report or 3 different reporters hide someone until reviewed; staff functions to close reports, hide, suspend, restore and keep evidence (`docs/moderation.md`); a photo's file can't be replaced while the photo exists |
| 1.8 | 2026-12-15 | Katherin | `push-dispatch` sends to FCM's `message.fid` target instead of the deprecated `message.token` |
| 1.7 | 2026-12-15 | Katherin | Push registration: the app registers through the `register_device` / `unregister_device` RPCs (not an Edge Function), asks for notification permission once the person has a live duo, and unregisters before sign-out. Devices are addressed by Firebase Installation ID, since FCM deprecated registration tokens |
| 1.6 | 2026-12-15 | Katherin | Device check: `attest-device` verifies a Firebase App Check token (App Attest / Play Integrity) and records it; while the per-project `attestation_required` setting is on, a new profile needs one. Checked at profile creation rather than before sign-up, because Supabase's sign-up hook can't receive a token and the check must also cover Apple and Google sign-in |
| 1.5 | 2026-12-15 | Katherin | Staging deploys: merge to `main` applies migrations and deploys Edge Functions to `doubledat-staging` from GitHub Actions; one-time setup in `docs/staging.md` |
| 1.4 | 2026-12-14 | Katherin | Invite codes are "XO" + 6 digits to match the D03 design; `accept_invite` allows 10 tries an hour and codes are unique among open invites only |
| 1.3 | 2026-12-14 | Katherin | Photos no longer wait for review: an uploaded photo is visible at once to the people allowed to see that person; moderation, when added, can reject a photo, which hides it again. Discover needs one photo per person that isn't rejected |
| 1.2 | 2026-12-13 | Katherin | Duo flow matches the D03 design: `accept_invite(code)` creates a pending duo, then the inviter calls `create_duo(duo_id, name, color)`. Mixed colors (DD-UXD-001 v2.1): new `colors` reference table with all 22 colors, matches unlock their mix for all four members, background enforced by foreign key + `set_background()` |
| 1.1 | 2026-12-12 | Katherin | Restructured to standard technical design format: requirements, STRIDE threat model, alternatives considered, risk register, approvals, glossary |
| 1.0 | 2026-12-12 | Katherin | Initial draft |

## 1. Introduction

Double Dat v1 runs on a managed Postgres backend (Supabase) behind a Flutter app, with every authorization rule enforced inside the database so a leaked API key or a modified app cannot read another person's data. This document covers the duos model (two friends match with another pair); couple-friend mode reuses the same tables later.

| Item | Decision |
| --- | --- |
| Product unit | A **duo** = two users; each user can be in up to 3 active duos |
| Match unit | Duo-to-duo, after a like passes the partner's 24-hour veto window |
| Backend | Supabase: Postgres 15+, Auth, Realtime, Storage, Edge Functions (Deno) |
| Client | Flutter (iOS + Android) talking to Supabase directly, never through a custom server in v1 |
| Region | US East (single region) |
| Launch scale target | 50,000 users, 5,000 daily actives, 200 messages per second at peak |
| Team | One founding engineer; everything must be operable by one person |

Guiding principles:

1. **Database is the gatekeeper.** Row Level Security (RLS) on every table; the app's anon key can do nothing RLS doesn't allow.
2. **Sensitive by default.** Orientation, gender identity, exact location, photos and messages are treated as sensitive personal data.
3. **Server decides what matters.** Matching, veto resolution, color unlocks and match creation run in database functions or scheduled jobs, never in the client.
4. **Managed over custom.** Use managed services until a measured limit forces a change.
5. **Delete means delete.** Account deletion removes personal data within 30 days, backups included.

### 1.1 Scope

In scope: backend services, data model, APIs, realtime, storage, security, privacy, operations and cost for the v1 duos app. Out of scope: the Flutter UI (see DD-UXD-001), marketing site, admin tooling beyond the moderation queue, couples mode.

### 1.2 Audience

Engineers building or reviewing the backend, security reviewers, and anyone approving launch readiness. Terms are defined in Appendix A.

## 2. Requirements

### 2.1 Goals and non-goals

Goals: ship a secure, single-region backend that supports the duo flow end to end; keep monthly infrastructure under $100 until 50,000 users; protect sensitive identity and location data by design.

Non-goals for v1: multi-region failover, end-to-end encrypted chat, a custom backend server, web client, machine-learning ranking.

### 2.2 Functional requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-01 | Users sign up with Apple, Google or an email code plus a password, and sign in with Apple, Google or the password | Must |
| FR-02 | Users keep one personal profile: photos, pronouns, gender identity, who they date, age range | Must |
| FR-03 | A user forms a duo with a friend through a single-use invite; at most 3 active duos per user | Must |
| FR-04 | Creating a duo unlocks its color; a match between two different-colored duos unlocks their named mix for all four members; the app background is white or any unlocked color | Must |
| FR-05 | Discover shows only duos where at least one pairing of the four people is mutually compatible | Must |
| FR-06 | One member's like becomes the duo's like unless the partner vetoes within 24 hours | Must |
| FR-07 | Mutual duo likes create a match and a four-person chat in the two duos' mixed color | Must |
| FR-08 | Any member can report, block, unmatch or leave a duo at any time | Must |
| FR-09 | Matched groups can propose and vote on date plans | Should |
| FR-10 | Duos can buy a shared subscription through the App Store or Google Play | Should |
| FR-11 | Users can export their data and delete their account in the app | Must |
| FR-12 | Couples mode (two partners meet another couple as friends) | Could, later |

### 2.3 Non-functional requirements

| ID | Category | Requirement |
| --- | --- | --- |
| NFR-01 | Availability | 99.5% monthly |
| NFR-02 | Performance | Chat delivery under 1 s and Discover under 800 ms, both at p95 |
| NFR-03 | Scalability | 50,000 users and 200 messages per second at peak without redesign |
| NFR-04 | Security | RLS enabled and tested on 100% of public tables; no privileged keys in the client |
| NFR-05 | Privacy | Orientation, birthdate and exact location never leave the database except to their owner |
| NFR-06 | Recoverability | Recovery point 24 hours (1 hour with point-in-time recovery); recovery time 4 hours |
| NFR-07 | Operability | One engineer can deploy, roll back and rotate keys in under 15 minutes |
| NFR-08 | Compliance | Account deletion completed within 30 days; app-store privacy requirements met |

## 3. System architecture

The Flutter app holds only a signed-in user's token and calls four Supabase services; anything privileged (push, moderation, billing, verification, deletion) runs in Edge Functions with server-only keys.

&#91;embedded content: Double Dat system architecture · v1\]

There is no custom application server in v1. Time-based logic (veto windows, expiring invites, inactive-duo cleanup) runs as `pg_cron` jobs inside Postgres, so it keeps working even if no client is online.

## 4. Technology stack and environments

Every piece below is a managed service with a free or low-cost starting tier, picked so one engineer can run production.

| Layer | Choice | Why |
| --- | --- | --- |
| Mobile app | Flutter 3, Riverpod, `supabase_flutter` | One codebase; founder already knows Flutter |
| Database | Supabase Postgres 15 + PostGIS + pg\_cron + pgcrypto | Relational data, geo queries, scheduled jobs, RLS |
| Auth | Supabase Auth: Sign in with Apple, Google, email OTP | Apple requires Sign in with Apple when other social logins exist |
| API | PostgREST (auto REST) + Postgres RPC functions | No server code for reads; complex writes are single transactions |
| Realtime | Supabase Realtime (Postgres changes + broadcast) | Chat, veto inbox, plan votes |
| Files | Supabase Storage, private buckets, signed URLs | Photos never public |
| Server logic | Supabase Edge Functions (TypeScript, Deno) | Third-party calls with secret keys |
| Push | Firebase Cloud Messaging (Android) + APNs via FCM | One API for both platforms |
| Photo moderation | AWS Rekognition or Hive moderation API | Nudity, violence, minors detection before a photo goes live |
| Verification | Persona or Veriff selfie liveness | Real-person and 18+ check |
| Subscriptions | RevenueCat over App Store and Google Play billing | Handles receipts, shared-duo entitlements |
| Email | Postmark | Login codes, security notices |
| Monitoring | Sentry (app + functions), PostHog (product analytics), Supabase logs | Crashes, funnels, query performance |
| Source and CI | GitHub + GitHub Actions; Supabase CLI migrations | Free for a solo repo |

| Environment | Supabase project | Data | Who uses it |
| --- | --- | --- | --- |
| Local | Supabase CLI in Docker | Seed script, fake users | Developer |
| Staging | `doubledat-staging` (Free plan) | Synthetic only, reset weekly | CI tests, TestFlight, internal testers |
| Production | `doubledat-prod` (Pro plan) | Real users | Public app |

Rules: no production data ever copied to staging; schema changes go local → staging → production only through migration files; production service-role key lives only in Supabase secrets and GitHub Actions secrets.

## 5. Data model

Twenty-nine tables in two schemas: `public` (reachable from the app through RLS) and `private` (no API access at all; only database functions read it). Sensitive personal fields live in `private.profile_sensitive`, so a misconfigured policy on a public table can never expose them.

| Table | Schema | Holds | Key rules |
| --- | --- | --- | --- |
| `profiles` | public | Name, pronouns, gender identity, who they're interested in, age range, bio, city, height, lifestyle answers, interests, prompts, background color | One row per auth user; background changes only through `set_background()`. The API returns only the columns shown on a profile; gender identity, `show_gender`, who they're interested in, age range and `show_orientation` come back only to their owner, through `my_profile()` |
| `colors` | public | All 22 colors: white, 6 duo colors, 15 named mixes (key, name, kind, hex, background tint, the two parent colors for a mix) | Read-only reference data, seeded by migration |
| `profile_sensitive` | private | Birthdate, orientation, exact location (PostGIS point), distance settings, what they're looking for, verification status | Never exposed; age and distance computed server-side |
| `photos` | public | Storage path, position (1 to 6), moderation status | Photos visible to others unless `rejected` |
| `duos` | public | Two members, name, color, status, group-hang flag | `member_a < member_b`; unique pair; max 3 active per user |
| `duo_invites` | public | Hashed invite code, inviter, expiry, result | 7-day expiry, single use; a code is unique among open invites only |
| `unlocked_colors` | public | User, color, the duo or match that unlocked it | One row per user and color; written only by `create_duo()` and match creation |
| `duo_likes` | public | From duo, to duo, who liked, veto deadline, status | One per duo pair |
| `passes` | public | From duo, to duo | Hides a duo for 90 days |
| `matches` | public | The two duos, mixed chat color (a `colors` key), status | Unique unordered pair |
| `messages` | public | Match, sender, body, type, timestamps | 2,000 character limit; soft delete |
| `plans`, `plan_options`, `plan_votes` | public | Date ideas, times, budgets, votes | Only the 4 members can read or write |
| `blocks` | public | Blocker user, blocked user | Applies to every duo either person is in |
| `reports` | private | Reporter, target, reason, details, review status | Write via RPC only; staff read only |
| `device_tokens` | private | Each device's FCM address (Firebase Installation ID), platform and time zone | `register_device` / `unregister_device` RPCs and `push-dispatch` only |
| `entitlements` | public | Duo, plan, expiry, store source | Written by billing webhook only |
| `account_holds` | private | Who is hidden or suspended, and whether reports did it automatically | Staff functions and `report()` only; never shown |
| `blocked_terms` | private | Words and phrases the text filter refuses | Staff edit it; never shown |
| `evidence` | private | A preserved copy of an account, for legal reports | Staff only; outlives the account; deleted after 1 year |
| `deletion_feedback` | private | Why people deleted their accounts: a reason, a comment and the month | Staff only; no user id or exact time; deleted after 1 year |
| `audit_log` | private | Security-relevant events, including every staff decision | Append-only |
| `waitlist_signups` | private | Website visitors' email, area, optional phone and referral source, status and dates | `join_waitlist` (service role) only; keeps only a keyed hash once someone leaves; deleted on the schedule in `docs/waitlist.md` |
| `waitlist_consents` | private | Consent given, confirmed, withdrawn or suppressed, with the notice version | Never edited; deleted with the signup |
| `waitlist_notices` | private | Versions of the age and consent wording | A version's wording never changes |
| `waitlist_cities` | private | City codes the website form offers | Must match the website's list (tested) |
| `waitlist_emails` | private | Outbox of confirmation emails: attempts and when sent or refused | Holds no address or link |
| `waitlist_links` | private | SHA-256 hashes of confirm and leave links | The links themselves are never stored; deleted with the signup |
| `waitlist_webhook_events` | private | IDs of handled Postmark reports | Deleted after 7 days |

Core schema (abridged; full migrations live in `supabase/migrations`):

```sql
create extension if not exists postgis;
create extension if not exists pg_cron;
create schema if not exists private;

-- reference data: white, 6 duo colors, 15 named mixes (names and hex from DD-UXD-001 sections 6.2 and 6.4)
create type color_kind as enum ('base', 'duo', 'mix');
create table public.colors (
  key text primary key,                       -- 'white', 'pink', ..., 'cotton_candy', 'oat_milk'
  name text not null unique,                  -- 'Cotton candy'
  kind color_kind not null,
  hex text not null check (hex ~ '^#[0-9A-F]{6}$'),
  tint_hex text not null check (tint_hex ~ '^#[0-9A-F]{6}$'),
  parent_low text references public.colors(key),   -- mixes only: the two duo colors,
  parent_high text references public.colors(key),  -- stored in sorted order
  check ((kind = 'mix') = (parent_low is not null and parent_high is not null)),
  check (parent_low < parent_high),
  unique (parent_low, parent_high)
);
-- example rows: ('pink','Pink','duo','#F8C8DC','#FDE7EF',null,null),
--               ('cotton_candy','Cotton candy','mix','#DCD3E9','#F0EDF6','blue','pink')

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  first_name text not null check (char_length(first_name) between 1 and 40),
  pronouns text[] not null default '{}',
  gender_identity text[] not null default '{}',
  interested_in text[] not null default '{}',   -- genders they date
  age_min int not null default 18 check (age_min >= 18),
  age_max int not null default 99 check (age_max >= age_min),
  bio text check (char_length(bio) <= 300),
  city text,
  background_color text not null default 'white' references public.colors(key),
  show_orientation boolean not null default false,
  show_gender boolean not null default true,
  height_cm int check (height_cm between 91 and 241),
  drinking text, smoking text, cannabis text, exercise text, kids text, -- each checked against its fixed choices
  interests text[] not null default '{}',   -- up to 5, from a fixed list
  prompts jsonb not null default '[]',      -- up to 3 of {"prompt": key, "answer": up to 150 characters}
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table private.profile_sensitive (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  birthdate date not null check (birthdate <= current_date - interval '18 years'),
  orientation text[],
  location geography(point, 4326),
  location_updated_at timestamptz, -- kept when the location is cleared
  max_distance_miles int not null default 25 check (max_distance_miles in (5, 10, 25, 50, 100)),
  look_farther boolean not null default false,
  looking_for text check (looking_for in ('serious', 'fun', 'friends', 'unsure')),
  verified_at timestamptz
);

create type duo_status as enum ('pending', 'active', 'paused', 'dissolved');
create table public.duos (
  id uuid primary key default gen_random_uuid(),
  member_a uuid not null references public.profiles(id),
  member_b uuid not null references public.profiles(id),
  name text check (char_length(name) <= 40),
  color text not null check (color in ('pink','blue','mint','peach','lavender','butter')),
  invited_by uuid not null references public.profiles(id),
  status duo_status not null default 'pending',
  group_hang_ok boolean not null default false,
  created_at timestamptz not null default now(),
  check (member_a < member_b),
  unique (member_a, member_b)
);

create type like_status as enum ('pending_veto', 'active', 'vetoed', 'expired');
create table public.duo_likes (
  id uuid primary key default gen_random_uuid(),
  from_duo uuid not null references public.duos(id) on delete cascade,
  to_duo uuid not null references public.duos(id) on delete cascade,
  liked_by uuid not null references public.profiles(id),
  status like_status not null default 'pending_veto',
  veto_deadline timestamptz not null default now() + interval '24 hours',
  created_at timestamptz not null default now(),
  unique (from_duo, to_duo),
  check (from_duo <> to_duo)
);

create table public.matches (
  id uuid primary key default gen_random_uuid(),
  duo_low uuid not null references public.duos(id),
  duo_high uuid not null references public.duos(id),
  mix_color text not null references public.colors(key),
  status text not null default 'active',
  created_at timestamptz not null default now(),
  check (duo_low < duo_high),
  unique (duo_low, duo_high)
);

create table public.unlocked_colors (
  user_id uuid not null references public.profiles(id) on delete cascade,
  color text not null references public.colors(key),
  source_duo uuid references public.duos(id) on delete set null,
  source_match uuid references public.matches(id) on delete set null,
  unlocked_at timestamptz not null default now(),
  primary key (user_id, color)
);

create table public.messages (
  id bigint generated always as identity primary key,
  match_id uuid not null references public.matches(id) on delete cascade,
  sender_id uuid not null references public.profiles(id),
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index on public.messages (match_id, created_at desc);

-- helper used by every policy: the duos the caller belongs to
create function public.my_duo_ids() returns setof uuid
language sql stable security definer set search_path = '' as $$
  select id from public.duos
  where (member_a = auth.uid() or member_b = auth.uid()) and status <> 'dissolved'
$$;
```

## 6. Core flows

Three flows carry the product: forming a duo, liking with a veto window, and showing only compatible duos. Each runs as a single database function so it either fully succeeds or changes nothing.

### Forming a duo and unlocking a color

1. Kat calls `create_invite()`; it returns a code of "XO" plus 6 random digits (like `XO482913`, shown as X and O tiles then the digits, per DD-UXD-001 D03), picks again if an open invite already has that code, and stores only its SHA-256 hash with a 7-day expiry. Codes made before this format (10 characters) keep working until they expire.
2. Kat shares the link (`doubledat.app/i/<code>`) by text; the link opens the app or the store.
3. Maya signs up, then calls `accept_invite(code)`. In one transaction it checks the hash, expiry and single use, that Maya isn't the inviter, that the two aren't already a duo, that neither person already has 3 live duos (pending, active or paused) and that there is no block between them. It then creates a **pending** duo and marks the invite used.
4. Kat's D03 screen shows "Maya accepted your invite". Kat names the duo and picks its color, then calls `create_duo(duo_id, name, color)`. Only the inviter can do this, only once, only with one of the 6 duo colors, and not with a color either friend already uses in another live duo. The duo becomes active and its color goes into `unlocked_colors` for both members.
5. Both phones get a realtime event and show the "Color unlocked!" screen. Choosing a background calls `set_background(color)`, which accepts only `white` or a color in that user's `unlocked_colors`. Direct updates to `profiles.background_color` are revoked; a check constraint can't enforce this because it can't read another table. A foreign key to `colors` rejects unknown values.

### Unlocking a mixed color on a match

1. When the match job creates a match, it looks up the mix in `colors` by the two duo colors (sorted, so pink + blue and blue + pink find the same row, Cotton candy). If both duos share a color, `mix_color` is that duo color and nothing is unlocked.
2. In the same transaction it inserts the mix into `unlocked_colors` for all four members with `source_match` set, using `on conflict do nothing` so a person who already has the mix keeps their original unlock.
3. The match push and realtime event carry a `new_color` flag per person, so D08 can show "New color unlocked" only to people who didn't have it.
4. Unmatching, leaving a duo or dissolving a duo never removes an unlocked color (`source_match` and `source_duo` are set to null). Whether a block should revoke a mix is an open decision (section 17).

### Like, veto, match

&#91;embedded content: Like, veto and match states\]

- `like_duo(from_duo, to_duo)` inserts a `pending_veto` like and pushes "Maya liked Jess & Priya. Veto?" to the other member.
- `veto_like(like_id)` works only for the duo's other member and only before `veto_deadline`; `approve_like(like_id)` ends the window early.
- A `pg_cron` job runs every minute: likes past their deadline become `active`, then the job checks for an active like in the opposite direction and, if found, inserts the match with the named mix color, unlocks the mix for all four members (see above) and sends four pushes. A unique index on the duo pair stops a double match if both sides activate in the same minute.
- Active likes with no reply expire after 30 days; passes hide a duo for 90 days.

### Showing only compatible duos

Discover calls `discover_duos(my_duo, limit 20)`, which applies every filter in SQL so the client never receives a duo it shouldn't see:

```sql
-- gender_identity and interested_in share one code list: woman, man, nonbinary
-- two people are compatible if each dates the other's gender and is in the other's age range
create function private.compatible(x uuid, y uuid) returns boolean
language sql stable set search_path = '' as $$
  select px.interested_in && py.gender_identity
     and py.interested_in && px.gender_identity
     and private.age_of(y) between px.age_min and px.age_max
     and private.age_of(x) between py.age_min and py.age_max
  from public.profiles px
  join public.profiles py on py.id = y
  where px.id = x
$$;

-- duos A(a1, a2) and B(b1, b2) work if either pairing is compatible;
-- duos that both allow group hangs skip the check
create function private.duos_compatible(a uuid, b uuid) returns boolean
language sql stable set search_path = '' as $$
  select (da.group_hang_ok and db.group_hang_ok)
      or (private.compatible(da.member_a, db.member_a) and private.compatible(da.member_b, db.member_b))
      or (private.compatible(da.member_a, db.member_b) and private.compatible(da.member_b, db.member_a))
  from public.duos da, public.duos db
  where da.id = a and db.id = b
$$;
```

The query also drops duos that are paused, already liked or passed, blocked by any of the four people, missing a photo for either person, or farther than the caller's distance (PostGIS `ST_DWithin` on the private location). A duo is as near as its nearer member, and one where neither person has a location isn't shown. Someone without a location of their own can't browse until they share one. Distance is returned rounded to whole miles. Results are ordered by those whole miles, then newest duo first, so the order doesn't give away finer distances. If nobody is left within the caller's distance and they turned on `look_farther`, the query runs once more at the next fixed step (100 miles becomes 150). Distance limits only what Discover shows: existing likes, matches and chats don't change when someone moves.

## 7. API specification

The app gets plain reads through PostgREST under RLS; every write that touches more than one row, or another person, goes through a named RPC that checks permissions itself. Direct `insert`/`update` on `duos`, `duo_likes`, `matches`, `unlocked_colors` and `entitlements` is revoked from the `authenticated` role.

### Database RPCs (called from the app)

| Function | Does | Guards |
| --- | --- | --- |
| `set_up_profile(...)` | Saves every setup answer, the distance and the location in one transaction | Everything `complete_profile` checks, plus height, city, interests, 1 to 3 prompts and the fixed choices. The app, not the server, asks for 2 photos |
| `edit_profile(...)` | Edits the profile and the setup answers in one transaction, with a new location when the city changed | Same checks; own profile only; never touches birthdate or orientation; 30 per day; the location limit below still applies |
| `my_profile()` | Returns the caller's own profile with every field | Self only |
| `complete_profile(...)` | Saves profile and private birthdate, orientation | Age 18+; a stored birthdate can't be changed; refuses a location (use `update_location`) |
| `update_profile(...)` | Edits name, pronouns, gender identity, interested in, age range and bio | Own profile only; never touches birthdate, orientation or location; 30 per day |
| `update_location(latitude, longitude)` | Saves the caller's location; returns false, changing nothing, when called too soon | Rounded to \~100 m before storing; at most every 15 minutes, even after `clear_location` |
| `clear_location()` | Deletes the caller's stored location | Self only |
| `set_max_distance(miles)` | Sets how far Discover looks | Must be 5, 10, 25, 50 or 100 |
| `my_discovery_settings()` | Returns whether the caller has a location, their distance, `look_farther` and what they're looking for | Self only; never the coordinates |
| `create_invite()` | Returns a one-time duo invite code | 5 open invites per user; 20 per day |
| `accept_invite(code)` | Creates a pending duo with the inviter; returns null for a code that matches no invite (or a blocked inviter), so the try still counts | 10 tries per hour per user (1 million codes, so guessing an open one is impractical); hash match, not expired, not used, not your own, not already a duo, both under 3 live duos, no block |
| `create_duo(duo_id, name, color)` | Inviter names the duo and picks its color; activates it and unlocks the color for both | Inviter only; duo pending; one of the 6 duo colors; color not in another live duo of either friend |
| `set_background(color)` | Changes app background | Must be `white` or a duo color or mix in the caller's `unlocked_colors` |
| `leave_duo(duo_id)` | Dissolves the duo, closes its chats | Member only; duo colors and mixes stay unlocked |
| `discover_duos(duo_id, limit)` | Returns compatible duo cards within the caller's distance, with whole miles | Member of `duo_id`; needs a location; max 50 per call; 300 cards per day |
| `like_duo(from_duo, to_duo)` / `pass_duo(...)` | Records a like or pass | Member of `from_duo`; 200 likes per duo per day |
| `veto_like(like_id)` / `approve_like(like_id)` | Partner decision | Other member only; before deadline |
| `send_message(match_id, body)` | Inserts a message | One of the 4 members; 30 messages per minute; not blocked |
| `unmatch(match_id)` | Ends a match for everyone | Any of the 4 members; the mix stays unlocked |
| `block_user(user_id)` | Blocks across all duos, ends shared matches | Self only |
| `report(target_type, target_id, reason, details)` | Files a report into `private.reports` | 10 per day; details 1,000 characters |
| `create_plan`, `add_plan_option`, `vote_plan` | Planning screen | Match members only |
| `request_account_deletion(reason, comment)` | Starts deletion and frees the email, unless the caller is hidden or under an open report; saves the optional reason and comment anonymously | Self only; known reasons; comment up to 500 characters |

### Edge Functions (server-only keys)

| Function | Trigger | Does |
| --- | --- | --- |
| `invite-link` | HTTPS GET | Deep link landing page for `doubledat.app/i/<code>` |
| `push-dispatch` | Database webhook on `notifications_outbox` | Sends FCM/APNs pushes; removes dead tokens |
| `report-alert` | Database (pg_net) after each report, and every minute while one waits | Emails the safety team the IDs and reasons of new reports; retried until sent or the report is closed |
| `waitlist` | Visitors of doubledat.co | Saves a waitlist signup after the bot check and limits, always giving the same answer; uses confirm and leave links. On staging only |
| `waitlist-dispatch` | Database (pg_net) after each signup, and every minute while an email waits | Sends waitlist confirmation emails, 500 an hour at most. On staging only |
| `waitlist-postmark` | Postmark webhook (Basic Auth) | Takes addresses off the waitlist after a permanent bounce, spam complaint or opt-out. On staging only |
| `photo-moderate` | Storage upload webhook | Runs image moderation; sets `approved` or `rejected` (rejected photos are hidden) |
| `verify-callback` | Verification provider webhook (signed) | Marks `verified_at`; flags age mismatches |
| `billing-webhook` | RevenueCat webhook (shared secret) | Upserts `entitlements` for the duo |
| `delete-account` | Queue job | Erases profile, photos, messages, tokens; files audit entry |
| `attest-device` | HTTPS POST (user JWT + `X-Firebase-AppCheck`) | Verifies a Firebase App Check token (RS256, Firebase's JWKS, project issuer and audience, app ID allow list) and records the device check in `private.device_attestations` |

All Edge Functions verify the caller's JWT or a webhook signature first, validate input with a schema (Zod), and return generic errors (no stack traces, no database messages). There are two exceptions, both for the waitlist. `waitlist`: website visitors have no account, so it requires the website's origin and per-network limits, plus a single-use Turnstile token to join, or the 256-bit token from an email to confirm or leave. `waitlist-postmark`: Postmark doesn't sign webhooks, so it requires Basic Auth over HTTPS.

## 8. Realtime chat, notifications and planning

Chat uses Supabase Realtime "Postgres changes" on `messages`, filtered by `match_id`; RLS applies to realtime too, so a client subscribed to a match it isn't in receives nothing.

- **Send path:** app calls `send_message()` → row inserted → Realtime delivers to the other 3 members in about 100–300 ms → a trigger writes a row to `notifications_outbox` for members who are offline.
- **History:** paged 50 messages at a time by `(match_id, created_at desc)` index; older pages load on scroll.
- **Typing indicators and "seen"** use Realtime broadcast (not stored) to keep database writes low.
- **Veto inbox and plan votes** subscribe to `duo_likes` and `plan_votes` rows for the user's duos.
- **Push:** the outbox pattern means a failed push never blocks a database write. `push-dispatch` sends in batches, retries 3 times with backoff, and deletes devices FCM reports as gone (`UNREGISTERED` or `INVALID_ARGUMENT`). Push text never includes message bodies ("New message from Jess & Priya"), so lock screens don't leak conversations.
- **Registering a device:** the app asks for notification permission once the person has a live duo (iOS allows one prompt), then registers its Firebase Installation ID with `register_device(token, platform, time_zone)`, limited to 50 a day. It registers again when the ID or time zone changes. Before sign-out it calls `unregister_device` and stops FCM delivering to the device, so a shared phone doesn't show the last person's pushes. `push-dispatch` sends to the ID in FCM's `message.fid` field, which rejects legacy registration tokens.
- **Quiet hours:** pushes for likes and veto reminders are held between 11 PM and 8 AM local time; match and message pushes are not.
- **Message retention:** messages are kept while the match is active; after an unmatch they are hidden from all members at once and hard-deleted after 30 days unless tied to an open report.

## 9. Media storage and moderation

Photos live in a private bucket. An uploaded photo is visible straight away, through short-lived signed URLs, to the people allowed to see that person (decision of 2026-12-14; photos no longer wait for review). Moderation can reject a photo later, which hides it again.

1. App resizes to max 1,600 px, converts to JPEG and strips EXIF data (GPS, device) before upload.
2. Upload goes to `photos/<user_id>/<uuid>.jpg`; a Storage policy allows each user to write only their own folder and never over a photo that still exists (so a reviewed file can't be swapped), max 5 MB, `image/jpeg` or `image/webp` only.
3. When added, `photo-moderate` runs the moderation API (nudity, violence, hate symbols, likely minor) after upload. Clean images are marked `approved`; borderline scores go to a manual review queue; clear violations are marked `rejected`, which hides them, and logged.
4. Other users only ever receive signed URLs that expire in 1 hour, generated by `discover_duos` and profile reads for people they are allowed to see.
5. Each person in a duo needs at least 1 photo that isn't rejected for the duo to appear in Discover (face detection comes with automated moderation).

Text moderation: first names, bios, cities, custom labels (pronouns, gender, who they date), prompt answers and duo names pass a filter for slurs and explicit terms on save. It sees through accents, look-alike letters, digits for letters, stretched and spaced-out letters. Words people use for themselves and everyday swearing are allowed; the list is `private.blocked_terms` (`docs/moderation.md`). Orientation stays in `private` and isn't checked. Chat messages are checked asynchronously; a hit sends the sender an "Are you sure?" prompt next time and adds weight to any report. Open reports from 3 different people, or one under-18 report, auto-hide the target until reviewed. A report about a duo counts for both its members.

- **Hidden** people's duos leave Discover in both directions and can't match. Their existing chats keep working.
- **Suspended** people are also signed out and banned, and their matches end.
- Dismissing the last open report about someone lifts an automatic hide. Someone whose earlier report about the same person was dismissed no longer triggers one.
- Staff work from `private.report_queue` with the functions in `docs/moderation.md`; each decision is written to `audit_log`.

## 10. Security design

Security rests on four layers: who you are (auth), what rows you can touch (RLS + RPC checks), how data is protected (encryption and minimization), and who holds the keys (secrets).

### Authentication

- Sign in with Apple, Google, or an email and password. Every email account starts with a 6-digit email code that lasts 10 minutes, then sets a password.
- Supabase Auth stores only a hash of the password. It needs 8 characters or more; the app also refuses common ones, and Supabase can refuse leaked ones where the plan allows it.
- Email confirmation is on, so a password set on someone else's address never works: confirming the address by code erases it.
- A forgotten password is replaced after a new email code. Changing a password signs out the other devices, and needs a sign-in from the last 24 hours.
- Neither signing in nor "Forgot your password?" says whether an address has an account.
- The app marks accounts that have a password in their own metadata. People can edit that, so it only picks the next screen and never grants access.
- Access tokens (JWT) last 1 hour; refresh tokens rotate on every use and are revoked on reuse (Supabase refresh-token rotation + reuse detection on).
- Tokens stored in iOS Keychain / Android Keystore via `flutter_secure_storage`, never in plain preferences.
- Re-authentication required for: changing email, unlinking a duo partner.
- Deleting the account needs only the word "delete" typed in the app. That stops accidents, not someone holding an unlocked phone or a stolen session: they could delete the account for good. Accepted so leaving is easy.
- Deleting bans the old account and frees its email, phone and Apple or Google sign-in at once, so the person can sign up again straight away as a new, empty account. The nightly job erases the rest.
- Someone who is hidden or under an open report also loses access at once, but their email is freed only by the nightly job. Until then they can't sign up again with it, and staff can still keep evidence that includes it. Suspending them after they delete doesn't make the wait longer. Suspended people can't delete their account, so their email stays banned.
- Selfie liveness verification required before a user can like or message; age from the verification provider must match the stated birthdate within 1 year or the account is held for review.

### Authorization (Row Level Security)

RLS is enabled and forced on every `public` table; the default for any new table is deny-all until a policy is written and tested. Examples:

```sql
alter table public.messages enable row level security;
alter table public.messages force row level security;

-- read: only the 4 people in the match
create policy messages_read on public.messages for select to authenticated
using (
  deleted_at is null
  and exists (
    select 1 from public.matches m
    where m.id = messages.match_id and m.status = 'active'
      and (m.duo_low in (select public.my_duo_ids()) or m.duo_high in (select public.my_duo_ids()))
  )
);

-- no direct writes; send_message() is the only way in
revoke insert, update, delete on public.messages from authenticated, anon;

-- profiles: you can read yourself, your duo partners and people you are matched with.
-- strangers' cards come only from discover_duos(), which returns a few at a time,
-- so nobody can page through the whole user table.
create policy profiles_read on public.profiles for select to authenticated
using (
  deleted_at is null
  and (id = auth.uid() or id in (select public.my_connection_ids()))
  and not public.is_blocked_either_way(id)
);

create policy profiles_update_self on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid());
```

RPC rules: every `security definer` function sets `search_path = ''`, checks `auth.uid()` membership explicitly, validates all arguments, and is granted `execute` only to `authenticated`. The `anon` role can call nothing except the invite landing page.

### Data protection

| Data | Classification | Protection |
| --- | --- | --- |
| Orientation, gender identity, birthdate | Sensitive personal | `private` schema or owner-only columns; orientation never sent to other users unless `show_orientation` is on |
| Exact location | Sensitive personal | Stored rounded to \~100 m; only distance in whole miles leaves the database; never logged. During setup and Edit profile the phone's own service (Apple on iOS, Google on Android) looks up the city name or its position, so that city or position goes to them |
| Photos | Personal | Private buckets, EXIF stripped, 1-hour signed URLs |
| Messages | Personal | Encrypted at rest (AES-256 disk encryption), TLS 1.2+ in transit; not end-to-end in v1 so reports can be reviewed |
| Verification images | Highly sensitive | Kept only by the verification vendor; we store pass/fail + timestamp |
| Payment data | Not held | Apple/Google + RevenueCat; we store entitlement only |

### Secrets and keys

- The app ships only the Supabase URL and anon key; both are public by design and useless without RLS gaps.
- The service-role key, vendor API keys and webhook secrets live in Supabase Edge Function secrets and GitHub Actions encrypted secrets only; never in the repo, the app, or logs.
- `gitleaks` runs on every push; keys rotate every 90 days and immediately after any suspected leak.
- Dashboard access: one owner account with hardware-key 2FA; production SQL editor use is logged in `audit_log` by convention.

### Abuse controls

- Rate limits in RPCs (per user per minute/day counters in `private.rate_limits`) plus Supabase's built-in auth limits.
- App Attest (iOS) and Play Integrity (Android), through Firebase App Check, checked by the `attest-device` Edge Function before a person's profile is created, to block scripted account farms. A script can still create a sign-in, but without a profile it can't be seen, like or message. The rule is enforced in the database (a trigger on new profiles) while the per-project `attestation_required` setting is on; it is off on local stacks, where simulators can't pass the check. App Check's one-time token consumption needs Google's server SDKs, so a token copied from a real device could be replayed until it expires (about an hour); one record per account and a limit of 10 checks an hour bound this.
- New accounts get lower daily like limits for their first 3 days.

## 11. Threat model (STRIDE)

The highest risks for a dating app are people, not servers: stalkers, catfish, harassers and scrapers. Each threat below has an owner control in this design.

| ID | STRIDE category | Threat | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- | --- | --- |
| T-01 | Information disclosure | Location stalking: repeated distance checks from fake locations to triangulate someone | Medium | High | Location rounded to \~100 m; distance in whole miles with a 1-mile floor, and results sorted by whole miles; fixed distance choices; 300 cards a day; location updates at most every 15 minutes; `look_farther` only moves to the next fixed step |
| T-02 | Information disclosure | Outing someone by reading their orientation or gender identity | Low | High | Orientation in `private` schema with opt-in display; column grants stop partners and matches reading gender identity, who someone wants to meet or their age range; none of it in analytics, logs or push |
| T-03 | Information disclosure | Profile scraping by paging through all users | Medium | Medium | No open profile reads; Discover returns 20 at a time, 300 per day; photo URLs expire in 1 hour |
| T-04 | Spoofing | Catfishing and bot accounts using stolen photos | High | High | Selfie liveness, face match to photos, App Attest / Play Integrity, new-account limits |
| T-05 | Spoofing | Minor signs up claiming to be 18+ | Medium | High | Birthdate check, verification age match, moderation "likely minor" flag, immediate hold and review |
| T-06 | Spoofing | Account takeover via stolen email or SIM swap | Low | High | Email confirmed by code before a password counts, 8-character minimum, common passwords refused, sign-in rate limits, refresh-token rotation with reuse detection, new-device email, re-auth for sensitive actions, except deleting the account (accepted, section 10); deleting voids codes already sent and never gives the old account back |
| T-07 | Spoofing / Tampering | Forged billing webhook grants a free subscription | Low | Medium | Signature check, idempotency keys, entitlement re-check against RevenueCat |
| T-08 | Tampering | Modified app writes rows directly (fake match, unearned color or mix unlock, background set to a locked color) | Medium | Medium | Direct writes revoked; all state changes only through guarded RPCs; `set_background()` checks `unlocked_colors` |
| T-09 | Repudiation | User denies sending an abusive message under review | Medium | Medium | Messages immutable to senders except soft delete; reported content kept until the case closes; the email of someone hidden or under an open report is kept until the nightly job (a report made after a deletion may find no email); `audit_log` of safety actions |
| T-10 | Denial of service | Flood of RPC calls or sign-ups | Medium | Medium | Per-user rate limits, auth rate limits, Cloudflare on the invite domain, attestation on sign-up |
| T-11 | Elevation of privilege | Reading another match's chat by guessing IDs | Low | High | RLS on every table, UUIDs, membership checks in RPCs, pgTAP tests in CI |
| T-12 | Elevation of privilege | Leaked service-role key | Low | Critical | Secret scanning, keys only in managed secrets, 90-day rotation, alerts on unusual service-role use |
| T-13 | Abuse (beyond STRIDE) | Harassment, slurs or threats in chat | High | High | No image sending in v1, report and block everywhere, slur detection, auto-hide on repeated reports. Accepted: someone who deletes their account can sign up again as a new person, at once or after the nightly job if hidden or reported, and old blocks and limits don't follow them |
| T-14 | Abuse (beyond STRIDE) | A friend refuses to leave a duo after a fallout | Medium | Low | Either member can leave instantly; leaving hides the duo everywhere |
| T-15 | Information disclosure | Finding out whether someone is on the waitlist of a dating app | Medium | High | `join_waitlist` returns nothing and public answers never differ; list in `private`; addresses kept as keyed hashes after leaving |
| T-16 | Denial of service / Abuse | Using the waitlist form to flood someone with email, or to run up cost | Medium | Medium | At most one request per address every 10 minutes and 5 until it is confirmed, enforced under a row lock; Turnstile check and 20 signups an hour per network (`take_waitlist_slot`, which stores only a daily keyed hash of the address); at most 500 emails an hour in all, the rest wait |
| T-17 | Spoofing / Repudiation | Signing up someone else, or disputing that consent was given | Medium | Medium | The confirmation page automatically posts the fragment token. A scanner that runs JavaScript can confirm without human intent. The token is stored as a hash and confirms only the original answers for 7 days. A new signup cannot change confirmed answers. Consent history records the exact wording. Leaving still requires a button press. |
| T-18 | Spoofing / Tampering | Forged or repeated bounce reports take people off the waitlist | Low | Low | Basic Auth with a long random password, compared in constant time; each report's ID handled once; a report can only remove an address, never add, confirm or reveal one |
| T-19 | Tampering / Elevation of privilege | A mistaken or malicious change reaches production through CI, or a workflow misuses the production token | Low | Critical | Only `v*` tags on commits in `main` deploy, after every test passes and the owner approves; the token lives only in the `production` environment, limited to `main` and `v*` tags; the deploy refuses staging's ref; account-wide Supabase tokens rotate every 90 days |

## 12. Privacy and compliance

Double Dat collects sensitive data (sexual orientation, gender identity, precise location), so privacy law and app-store rules shape the design from day one. This section is an engineering checklist, not legal advice; have a lawyer review the privacy policy and terms before launch.

- **Consent:** orientation is optional and collected with a separate, explicit consent toggle; location permission is requested only from Discover, after a screen that explains why, with "while using the app" scope and approximate accuracy (`ACCESS_COARSE_LOCATION` on Android, `NSLocationDefaultAccuracyReduced` on iOS). The app rounds it to \~100 m before sending it. "Stop using my location" in Me deletes it. iOS builds for the App Store set `BYPASS_PERMISSION_LOCATION_ALWAYS=1`, so the `geolocator` plugin leaves out the "always" permission the app never uses.
- **Data minimization:** no contacts upload, no background location, no advertising IDs, no third-party ad SDKs.
- **User rights:** in-app "Download my data" (JSON export by email within 7 days) and "Delete my account" (personal data erased within 30 days; backups age out within 30 days). The email is erased at once, or by the nightly job for someone hidden or under an open report.
- **Why people leave:** answering is optional. Answers are kept for a year in `private.deletion_feedback`, with only the month, so they can't be tied to an account. Comments are free text, so someone may still name themselves.
- **Duo data on deletion:** the deleted person's messages are replaced with "Deleted user"; their duos dissolve; partners keep their unlocked colors.
- **US state privacy laws:** treat orientation, gender identity and precise location as sensitive data under laws like California's CPRA, and honor opt-out and limit-use requests.
- **App Store and Google Play:** privacy nutrition labels and data-safety forms filled from this document; Sign in with Apple offered; in-app account deletion required; 17+/Mature age rating; user-generated content rules require report, block and a published moderation contact.
- **Vendors:** sign data processing agreements with Supabase, the verification vendor, the moderation vendor, RevenueCat, Postmark, Sentry and PostHog; turn off IP capture and session replay in analytics.
- **Law enforcement and safety requests:** written process; data disclosed only with valid legal process, except imminent-harm emergencies.

## 13. Reliability, observability and backups

Targets for v1: 99.5% monthly availability, chat delivery under 1 second at p95, Discover load under 800 ms at p95, recovery point objective of 24 hours (1 hour once point-in-time recovery is added) and recovery time under 4 hours.

| Signal | Tool | Alert when |
| --- | --- | --- |
| App crashes | Sentry (Flutter SDK) | Crash-free sessions under 99.5% |
| Edge Function errors | Sentry + Supabase function logs | Error rate over 2% for 5 minutes |
| Slow queries | Supabase query performance, `pg_stat_statements` | Any query over 500 ms p95 |
| Database health | Supabase reports | CPU over 80% or disk over 75% |
| Cron jobs | `cron.job_run_details` + heartbeat row | Veto job hasn't run for 5 minutes |
| Push delivery | Outbox table counts | Over 500 unsent rows for 10 minutes |
| Safety queue | Admin dashboard | Any minor-safety report older than 1 hour; any report older than 24 hours |
| Product funnel | PostHog | Invite-accept or match-to-plan rate drops 30% week over week |

Logs never contain message bodies, locations, orientation, tokens or full email addresses; a logging helper redacts these fields.

**Backups:** Supabase daily backups on the Pro plan, plus a weekly encrypted `pg_dump` to a separate cloud storage account (30-day retention) so a single account problem can't destroy all copies. Add point-in-time recovery once revenue covers it. A restore drill into staging runs every quarter.

**Incident plan:** a one-page runbook covers outage, data leak and safety emergencies: who to contact, how to pause sign-ups (feature flag), how to rotate keys, and the 72-hour window for notifying affected users and regulators of a breach where required.

## 14. CI/CD and testing

Every change ships through GitHub Actions; nothing reaches production by hand except emergency key rotation.

1. **Pull request:** lint (`dart analyze`, `deno lint`), unit tests, `gitleaks`, and `supabase db lint`.
2. **Database tests:** spin up local Supabase in CI, apply all migrations, run pgTAP tests. Every RLS policy has tests proving a stranger, a duo partner and a match member each see exactly what they should, and every RPC has a test for each guard. The `colors` seed is tested against the averaging rule: every mix's hex must equal the rounded channel average of its two parents.
3. **Integration tests:** Edge Functions tested with mocked vendors; webhook tests include bad signatures and replayed events.
4. **End-to-end:** Flutter integration tests (Patrol) run the main path on Android emulator and iOS simulator against staging: sign up → invite → duo → color unlock → like → veto → match → mix unlock → message.
5. **Merge to main:** migrations and functions deploy to staging (the `Deploy to staging` job: `supabase db push`, then `supabase functions deploy`, never the seed; setup and limits in `docs/staging.md`); TestFlight and Play internal builds via Fastlane (not set up yet).
6. **Release tag:** a `v*` tag on a commit in `main` reruns every test, lists the changes, then waits for approval in the `production` environment before `supabase db push` and `supabase functions deploy` (`.github/workflows/release.yml`, setup in `docs/production.md`). Until the app launches only the waitlist functions go to production. App store submission comes later.

Migration rules: additive changes first (new columns nullable), backfill, then enforce; never drop a column in the same release that stops using it. Dependabot keeps packages current; a monthly security review checks Supabase advisors (RLS disabled, exposed functions, leaked-password and auth settings).

## 15. Cost and capacity plan

The whole backend runs for about $25–60 a month at launch; the only cost that grows quickly with users is identity verification, which is paid per check.

Supabase Pro meters ([pricing](https://supabase.com/pricing), checked 2026-12-12):

| Meter | Included in Pro ($25/month) | Overage |
| --- | --- | --- |
| Monthly active users | 100,000 | $0.00325 per user |
| Compute | $10 credit (covers Micro, 1 GB RAM) | Small (2 GB) is $15/month |
| Database disk | 8 GB | $0.125 per GB |
| File storage | 100 GB | $0.0213 per GB |
| Egress | 250 GB | $0.09 per GB |
| Realtime connections | 500 concurrent | $10 per 1,000 |
| Realtime messages | 5 million per month | $2.50 per million |
| Edge Function calls | 2 million per month | $2 per million |
| Backups | Daily, 7-day retention | Point-in-time recovery $100/month |

Estimated monthly cost by stage (vendor prices other than Supabase are approximate; confirm before committing):

| Stage | Users | Supabase | Other services | What changes |
| --- | --- | --- | --- | --- |
| Beta, one campus | Up to 5,000 | $25 (Micro) | \~$0–30: free tiers of Sentry, PostHog, Postmark, RevenueCat; moderation on low volume | Staging on Free plan |
| City launch | 5,000–50,000 | \~$40–60 (Small compute, extra realtime connections) | Verification fees per check; moderation per image | Add weekly off-site dump |
| Multi-city | 50,000–150,000 | \~$100–400 (larger compute, MAU overage past 100,000, point-in-time recovery) | Paid tiers of monitoring tools | Read replica; move heavy matching to a nightly precomputed candidates table |

One-time and yearly: Apple Developer Program $99 per year, Google Play $25 once, domain \~$15 per year.

Scaling triggers, in the order they will likely hit:

1. **Discover query slows past 500 ms:** precompute a `candidate_duos` table nightly per duo and refresh on profile change.
2. **Realtime connections pass 500 concurrent:** expected around 3,000–5,000 daily actives; budget the add-on.
3. **Verification cost per user rises:** verify on first like instead of at sign-up, so browsers who never engage cost nothing.
4. **Photo egress grows:** serve images through Supabase's CDN cache and smaller thumbnails on Discover cards.

## 16. Alternatives considered

Supabase was chosen because it gives a relational database, row-level security, auth, realtime and storage in one managed service a single engineer can run.

| Option | Pros | Cons | Decision |
| --- | --- | --- | --- |
| **Supabase (Postgres)** | SQL joins for duo-to-duo matching; RLS; PostGIS; low cost; open source, so it can be self-hosted later | Smaller ecosystem than Firebase; realtime connection limits need budgeting | **Chosen** |
| Firebase (Firestore) | Mature mobile SDKs, offline sync, strong push integration | Matching four people across collections is awkward in a document store; security rules are harder to test than SQL policies; costs grow per read | Rejected |
| Spring Boot API on AWS (RDS Postgres) | Full control; founder knows Java and Spring | Builds and runs auth, realtime, storage and infrastructure by hand; slower to ship; more to secure | Revisit after product-market fit |
| Third-party chat (Stream, Sendbird) | Moderation and chat features out of the box | Monthly per-user pricing; messages stored with another vendor | Rejected for v1; revisit if chat features grow |
| End-to-end encrypted chat | Strongest message privacy | Safety team could not review reported messages; harder key management across four people | Deferred |

## 17. Risks, open decisions and delivery plan

Five decisions are still open; the build order below puts the security foundation first so nothing is retrofitted later.

**Risk register**

| ID | Risk | Likelihood | Impact | Response |
| --- | --- | --- | --- | --- |
| R-01 | Supabase outage or account problem | Low | High | Weekly off-site encrypted dump; documented restore drill |
| R-02 | Vendor price changes (verification, moderation) | Medium | Medium | Abstract vendors behind Edge Functions so they can be swapped |
| R-03 | Safety incident goes viral | Medium | High | Moderation queue SLAs, incident runbook, verified-only messaging |
| R-04 | Single-engineer bus factor | High | High | Everything in migrations and CI; runbooks in the repo; no manual production changes |
| R-05 | App store rejection over user-generated content rules | Medium | Medium | Report, block, moderation contact and deletion shipped before first submission |

**Open decisions**

- [ ] Verification timing: at sign-up (safer) or at first like (cheaper)?
- [ ] Verification vendor: Persona vs Veriff, after pricing quotes.
- [ ] Does a dissolved duo's color stay unlocked? (Recommended: yes.)
- [ ] Should a block or report soon after a match revoke the mix it unlocked? (Current design: no; revoking would discourage matching just to collect colors.)
- [ ] Group-hang matching: require both duos to opt in, or either one?
- [ ] Subscription: billed to one friend and shared with the duo, or split between both?

Build order (about 10 weeks part-time):

1. **Weeks 1–2:** Supabase projects, migrations for profiles, duos, invites, colors; RLS + pgTAP tests; auth with Apple, Google, email.
2. **Weeks 3–4:** profile setup, photo upload + moderation, invite links, `colors` reference table, color unlock and background picker.
3. **Weeks 5–6:** Discover RPC with compatibility rules, likes, veto inbox, cron job, matches and mix unlocks.
4. **Weeks 7–8:** chat, push outbox, report, block, leave duo, account deletion and export.
5. **Week 9:** verification, App Attest / Play Integrity, rate limits, Sentry and PostHog.
6. **Week 10:** planning screen, RevenueCat, security review against this document, TestFlight beta at one campus.

## 18. Approvals

| Role | Name | Decision | Date |
| --- | --- | --- | --- |
| Author, founding engineer | Katherin |  |  |
| Security reviewer |  |  |  |
| Mobile engineer |  |  |  |

## 19. References

- [Supabase pricing](https://supabase.com/pricing), checked 2026-12-12
- [DD-UXD-001 Double Dat Design Document](https://claude.ai/artifact/4fQBbShmK3gcFCakW4iR52)
- [Double Dat design canvas](https://claude.ai/artifact/32QhCMBQjC3fus23NcjXsa)
- OWASP Mobile Application Security Verification Standard (MASVS) and OWASP Top 10, used as the security review checklist
- Microsoft STRIDE threat modeling categories, used in section 11

## Appendix A. Glossary

| Term | Meaning |
| --- | --- |
| Duo | Two friends who date together as a pair in the app |
| Match | Two duos who both liked each other |
| Veto window | The 24 hours a duo partner has to block a like their friend made |
| Unlocked color | A background color a user earns by creating a duo in that color, or a mix earned by matching |
| Mixed color (mix) | The average of two duo colors, with a fixed name such as Cotton candy; the match's group chat color, unlocked as a background for all four members |
| RLS | Row Level Security: Postgres rules that decide which rows each signed-in user can read or write |
| RPC | A database function the app calls by name, used for every multi-row or cross-user write |
| Edge Function | Server-side TypeScript function on Supabase that holds secret keys |
| JWT | The signed token that proves who a request comes from |
| PITR | Point-in-time recovery: restore the database to any moment in the retention window |
| RPO / RTO | Recovery point objective (data loss allowed) / recovery time objective (downtime allowed) |
| STRIDE | Threat categories: Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege |
