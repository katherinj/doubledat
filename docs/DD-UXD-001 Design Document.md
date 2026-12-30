# Double Dat — Design Document

Dec 13, 2026 · @Katherin

| Field | Value |
| --- | --- |
| Document ID | DD-UXD-001 |
| Document type | UX/UI design specification |
| Version | 2.7 |
| Status | Draft, in review |
| Owner | Katherin, founding engineer and designer |
| Reviewers | Mobile engineer (to be named), accessibility reviewer (to be named) |
| Classification | Internal |
| Related documents | [DD-TDD-001 Backend Infrastructure & Security Design](https://claude.ai/artifact/JTYRJxcbx1Udb9e5YhEQGS) · [Design canvas, "Duos (v2)" page](https://claude.ai/artifact/32QhCMBQjC3fus23NcjXsa) |

**Revision history**

| Version | Date | Author | Changes |
| --- | --- | --- | --- |
| 2.7 | 2026-12-29 | Katherin | The birthday step asks if the age is right (5.1); deleting an account asks to type "delete" and, if they like, why, with no email code (D14) |
| 2.6 | 2026-12-29 | Katherin | The splash stays for at least one heartbeat, then fades into the next screen; the Welcome sparkles twinkle and drift; text boxes keep the same ink outline and shadow while typing (6.5); the code email uses the sticker look, with the XO sticker before the digits. Accounts have a password (#5): sign-up is email, code, password, profile, and signing in uses email and password. Selected answers and setup progress are pink; height is picked on a ruler that slides sideways; example text in a text box goes away while typing there (5.1, 6.5) |
| 2.5 | 2026-12-28 | Katherin | Profile setup (D02) follows the sticker canvas: sign-in by email code, eight profile steps, then three "what you're looking for" steps (section 5.1). New answers: height, lifestyle, interests, prompts and what you're looking for. 6 photo slots, at least 2 to finish setup. Pronouns and bio move to Edit profile. Gender can be hidden; who you want to meet and your age range are never shown |
| 2.4 | 2026-12-27 | Katherin | Sticker look for the splash and Welcome (D01): new section 6.5, bright blue background, sticker logo and buttons, new copy, and links to the Terms, Privacy and Cookies pages. "A friend invited me" leaves Welcome; friends enter their code from the Duos tab. Other screens keep the pastel look |
| 2.3 | 2026-12-18 | Katherin | Location and distance: Discover (D06) asks for an approximate location before showing duos and suggests a wider distance when empty; Me (D14) sets the distance and can delete the location |
| 2.2 | 2026-12-15 | Katherin | Report reasons (D12): added "Seems under 18" |
| 2.1 | 2026-12-13 | Katherin | Mixed colors: named all 15 two-color mixes, made matching unlock the mix as a background, added mix background tints |
| 2.0 | 2026-12-12 | Katherin | Rewritten for duos (two friends double dating with another pair) and the color-unlock system; restructured to standard specification format with requirements, user stories, metrics, approvals and glossary |
| 1.0 | 2026-12-12 | Katherin | Initial version for couples meeting couples (now planned as a later mode) |

## 1. Introduction

### 1.1 Purpose

This specification is the source of truth for the Double Dat v2 user experience: user flow, screens, visual design system, components, interaction, accessibility and content. Engineers build from it; QA tests against it. Where it disagrees with the canvas, this document wins and the canvas is updated.

### 1.2 Product summary

| Item | Detail |
| --- | --- |
| Product | Double Dat, iOS and Android app |
| Core job | Two friends form a duo, match with another duo, and plan a double date |
| Audience | Adults 18+ of any gender and orientation; launch focus ages 21–30 in one city or campus |
| Relationship type | Dating as pairs of friends; a "group hang" option for platonic nights out |
| Account model | One personal profile per person; up to 3 active duos, each with a different friend |
| Signature mechanic | The app starts white; each duo you create unlocks its color, and each match unlocks the mix of the two duos' colors; your background can be white or any unlocked color |
| Look and feel | Baby-shower pastels (soft pink, baby blue, mint, peach, lavender, butter) on white; rounded type |
| Base frame | 390 × 844 pt (iPhone 14/15), scales to 360–430 pt widths |

### 1.3 Scope

In scope: onboarding, personal profile, duo creation and color unlock, Discover with duo switcher, veto inbox, match, group chat, planning, duo management, background picker, safety, notifications, settings and date recap.

Out of scope for v2: couples mode (planned as a later mode), events and ticketing, video calls, web app, dark mode.

### 1.4 Intended readers

Flutter engineers, QA, designers, accessibility reviewers and anyone approving launch. Terms are defined in Appendix A.

## 2. Goals, success metrics and requirements

### 2.1 Goals and non-goals

Goals: make it easy and fun to bring a friend; turn matches into real plans; make every pairing of genders and orientations feel welcome; reward duo creation with visible personal style (color).

Non-goals: solo one-on-one dating, endless swiping engagement loops, public social feeds.

### 2.2 Success metrics (first 90 days in the launch market)

| Metric | Target |
| --- | --- |
| Invite acceptance (invites that become a duo) | 40% or more |
| Onboarding completion (profile + first duo) | 60% or more |
| Match to booked plan | 20% or more |
| Duos going on a second double date | 25% or more |
| Users who unlock a second color (make a second duo) | 20% or more |
| Crash-free sessions | 99.5% or more |

### 2.3 User stories

| ID | As a… | I want to… | So that… | Screens |
| --- | --- | --- | --- | --- |
| US-01 | New user | Set up my own profile once | Every duo I join uses it | D02 |
| US-02 | User | Invite a friend and pick our duo's color | We can start matching together and I unlock a color | D03, D04 |
| US-03 | User with several friends | Keep a separate duo with each friend | I can go out with different people | D05, D06 |
| US-04 | User | See only duos where the pairing works for everyone | No one is shown people who don't date their gender | D06 |
| US-05 | Duo member | Approve or veto my friend's like | We never get pulled into a date one of us didn't want | D07 |
| US-06 | Duo member | Chat with the other duo in one group | All four of us can plan together | D08, D09 |
| US-07 | Matched group | Vote on an idea, time and budget | The date actually happens | D10 |
| US-08 | User | Choose white or an unlocked color as my background | The app feels like mine | D04, D15 |
| US-09 | Any user | Report, block, unmatch or leave a duo instantly | I stay safe and in control | D11, D12, D14 |

## 3. Design principles and inclusivity

Every pair of friends should see themselves in the app on the first screen and never be forced into a label.

1. **Any pair, no assumptions.** Duos can be any mix of genders; nothing assumes a man and a woman. Copy says "you two", "your friend" and "duo".
2. **Self-described identity.** Pronouns and gender are multi-select chips with a free-text option. Orientation is optional and hidden by default.
3. **Compatibility is invisible.** The app quietly shows only duos where at least one pairing of the four people works for everyone; it never announces who is paired with whom.
4. **Two friends, one voice.** Either friend can like, the other can veto within 24 hours, and either can leave a duo at any time.
5. **Color is earned.** The app starts white; color is a reward for bringing friends, never a paywall.
6. **Soft, not childish.** Pastels and rounded type feel warm and playful; navy text keeps everything readable.

Sample content deliberately varies: Kat & Maya (she/her + she/her), Jess & Priya (she/her + she/they), Kat & Alex, Rico & Dev, Sam & Theo.

## 4. Information architecture and user flow

Each person completes onboarding once (D01–D02); every duo they form (D03–D04) then runs its own loop of Discover, veto, match, chat and planning. The tab bar has four tabs: Discover, Duos, Inbox and Me.

&#91;embedded content: Double Dat user flow · 16 screens, 1 decision\]

A heart becomes the duo's like only if the partner doesn't veto within 24 hours, and becomes a match only when the other duo also likes back; passes and vetoes are never shown to anyone. Report or block (D12) is reachable from every duo card, profile and chat.

## 5. Screen specifications

The app has 16 screens. D01–D08 and D15 are designed on the canvas's "Duos (v2)" page; the rest adapt the matching v1 couples screens to duos (swap couple wording and colors for duo ones), noted in the last column.

| ID | Screen | Purpose | Key components | States | Goes to | Design status |
| --- | --- | --- | --- | --- | --- | --- |
| D01 | Welcome | First impression in the sticker look (6.5); create an account or sign in. The splash before it is the pink heart badge on the same blue | Sticker logo, 4 sparkles, tagline, pink "Create an account" and cream "Sign in" buttons, line linking to Terms, Privacy Policy and Cookies Policy | Default; splash: loading, failed to load (message and "Try again") | D02 | Designed |
| D02 | Your profile | One personal profile per person, set up once in small steps in the sticker look (5.1) | Email and code screens, 8 profile steps, 3 "looking for" steps, progress bar, back button; Edit profile shows the same questions on one page | Default, answer missing or invalid, code wrong or expired, city not found, saving, failed to save | D05 | Designed |
| D03 | Make a duo | Invite a friend, name the duo, pick its color | Friend status row, duo-name input, 6 color swatches, live duo preview card | Waiting for friend, friend joined, invite expired, 3-duo limit reached | D04 | Designed |
| D04 | Color unlocked | Celebrate the unlock; offer it as background | Full-screen tint, lock-open badge, "1 of 3 colors" progress pill, two buttons | Default | D05 | Designed |
| D05 | Your duos | Manage up to 3 duos | Duo cards in their colors with stats, locked third slot, tab bar | 1, 2 or 3 duos; duo paused | D06, D03 | Designed |
| D06 | Discover | Browse duos while "swiping as" one of your duos | Duo switcher pills, duo card (two photos, names, ages, pronouns, bio, tags), pass / heart / save, tab bar | Default, empty (no duos nearby), loading, daily limit, location not shared, location blocked, location off on the phone | D07, D11 | Designed |
| D07 | Inbox | Approve or veto a friend's like; see waiting likes and chats | Veto card with countdown, "Veto" / "I'm in" buttons, waiting rows, chat rows | Has pending veto, nothing pending | D08, D09 | Designed |
| D08 | It's a double! | Celebrate a match | Tilted duo cards, heart badge, color-mix card with the mix name, "New color unlocked" badge, primary button, text link | Default, mix already unlocked, same color (no mix) | D09, D06 | Designed |
| D09 | Group chat | Four-person chat in the mixed color | Header with 4 avatars, color-mix pill, icebreaker, bubbles in each duo's color, quick actions, composer | Default, typing, unread, new match | D10 | Adapt from S09 |
| D10 | Plan the double date | Agree on idea, time, budget | Vote bars, suggest-idea row, detail tiles, "Lock it in" | Voting, locked plan | D16 | Adapt from S10 |
| D11 | Duo profile | Full view of another duo | Two photos, names, ages, pronouns, prompts, tags, overflow menu, invite button | Default | D08, D12 | Adapt from S12 |
| D12 | Report or block | Safety actions | Bottom sheet, reason radio list, block toggle, destructive button | Default, submitted | Back | Adapt from S13 |
| D13 | Notifications | Likes, vetoes, matches, messages, plan updates | Grouped rows, unread dots | Default, empty | D07, D08, D09, D10 | Adapt from S14 |
| D14 | Me and settings | Profile, privacy, duos, account | Profile card, settings rows (including the Discover distance: up to 5, 10, 25, 50 or 100 miles, 25 to start; and "Stop using my location"), toggles, leave-duo and delete actions | Default, profile paused | D02, D05, D15 | Adapt from S15 |
| D15 | App background | Choose white or an unlocked color | Radio list with swatches in two groups (Duo colors, Mixes), locked slot, "still to discover" placeholders, "x of 15 mixes" counter, live background | White, duo color, mix | Back | Designed |
| D16 | Date recap | Rate the night, plan another | Avatars, reaction chips, "double again?" chips, private note | Default, submitted | D10, D05 | Adapt from S16 |

### 5.1 Sign-in and profile setup (D02)

Source: "Final Flow", #6 to #18, on the [sticker canvas](https://claude.ai/artifact/TNh9HrfPZG2zYKDK4A6Jyy). Phone sign-up (#3 and #4) is put off because text messages cost money, so an email code takes its place. The password screen (#5) says "with your email" instead of "with your number".

| Step | Asks | Rules |
| --- | --- | --- |
| Email, then code | Email address, 6-digit code | The code lasts 10 minutes and checks itself on the last digit; "Resend" after 60 seconds. "XO –" is a sticker, not part of the code: the cursor starts in the first empty box, and pasting keeps only the digits. Tapping a box moves the cursor there. Backspace empties a box, then the one before; the other digits stay put. After a wrong code the digits stay, and it's sent again only once one changes |
| Password | Password, typed twice | At least 8 characters, not a common one, and both match; an eye button shows it. Going back signs out |
| 1 | First name, birthday | 18 or over; a pop-up ("You're 28?") confirms the age, once per birthday, because it can't be changed later; only the age is shown |
| 2 | How you identify | Woman, man, nonbinary (at least one, because matching uses them), plus "Add your own words"; a checkbox shows or hides it on the profile |
| 3 | Height | 3'0" to 7'11", on a ruler that slides sideways ("Height options", F), in feet and inches or centimeters |
| 4 | Where you live | Current location, or a typed city that the phone can find; only the city is shown |
| 5 | Photos | 6 slots, at least 2; hold and drag to reorder; the first is the main one |
| 6 | Lifestyle | Drinking, smoking, cannabis, working out, kids; all optional, can be skipped, and skipped ones stay off the profile |
| 7 | Interests | Up to 5 of 18 |
| 8 | Prompts | 1 to 3 of 10, up to 150 characters each |
| Looking for 1 | Who you want to meet | Men, women, nonbinary people, or everyone; never shown |
| Looking for 2 | Age range, distance | 5, 10, 25, 50 or 100 miles; "Show duos a little farther away if I run out" looks one distance step farther when nobody is left, and never widens the age range |
| Looking for 3 | What you're looking for | Something serious, something fun, new friends, still figuring it out; never shown |

- Signing in asks for the email and password. "Forgot your password?" sends a code, then asks for a new password. It never says whether an email has an account.
- Answers stay filled in when going back, and everything is saved together at the end. Closing the app before the end starts setup again.
- Setup ends on Your duos (D05).
- Edit profile has the same questions except the birthday, photos and distance, plus pronouns and bio. Photos and distance are changed on Me (D14).
- Interests and what someone is looking for are saved but don't affect matching yet.

## 6. Color system

Pastel pink and baby blue are the brand pair; all text is dark navy on light pastel, so contrast stays high everywhere.

### 6.1 Core tokens

| Token | Hex | Use | Contrast note |
| --- | --- | --- | --- |
| `color.bg` | #FFF8FB | App background (warm white) | — |
| `color.surface` | #FFFFFF | Cards, inputs, sheets, tab bar | — |
| `color.ink` | #2B2D42 | All primary text, icons, outlines | About 13:1 on bg |
| `color.ink.muted` | #5C5F73 | Secondary text, labels, captions | About 6:1 on bg |
| `color.pink` | #F8C8DC | Primary buttons, "your" duo, selected chips | Ink on pink about 9:1 |
| `color.pink.soft` | #FDE7EF | Chip and tile fills | — |
| `color.pink.strong` | #F4B6C9 | Progress, toggles on, selected borders, sparkles | Decorative only |
| `color.pink.text` | #C9507F | Large accent letters (the X in XOXO) | 22 px+ bold only |
| `color.blue` | #BFDDF5 | Secondary actions, "their" duo | Ink on blue about 10:1 |
| `color.blue.soft` | #E4F1FB | Chip and tile fills | — |
| `color.blue.strong` | #A9D1F0 | Slider fill, selected borders, sparkles | Decorative only |
| `color.blue.text` | #3D7DB5 | Large accent letters (the O in XOXO) | 22 px+ bold only |
| `color.lavender` | #DCD2E8 | Default pink + blue mix; match and chat accents | Ink on lavender about 9:1 |
| `color.lavender.bg` | #F3EEF8 | Chat and match screen background | — |
| `color.border` | #F1E4EA | Input and outline-button borders, dividers | — |
| `color.border.dashed` | #E7D3DC | "Add" chips, empty slots | — |
| `color.success` | #2E7D5B | "Joined", confirmations | About 5:1 on white |
| `color.danger` | #C0392B | Report, block, delete, errors | About 5:1 on white |

Before a user unlocks any color, the app is white (`color.surface` as background) and every primary action uses `color.ink` fill with white text (about 13:1 contrast); selected chips and progress also use ink. The splash, Welcome (D01), sign-in, profile setup and Edit profile (D02) are the exception: they use the sticker look (6.5).

### 6.2 Duo colors and the unlock system

Each duo picks one of six colors when it is created (D03). That color fills the duo's card, avatars, chat bubbles and "swiping as" pill, and is unlocked for both members to use as their app background.

1. A new account has one background option: White.
2. Creating a duo unlocks its color for both friends and shows the "Color unlocked!" screen (D04).
3. A user can hold up to 3 active duos, so up to 3 unlocked colors from duos; colors stay unlocked if a duo is later dissolved.
4. Two duos a user belongs to can't share a color, so each unlock is a new color.
5. The background picker (D15) lists White plus every unlocked color in two groups, Duo colors and Mixes (6.4); the remaining colors show as dashed "still to discover" circles.
6. Matching unlocks more colors: see 6.4.

| Name | Hex |
| --- | --- |
| Pink (default) | #F8C8DC |
| Blue | #BFDDF5 |
| Mint | #C8EBD9 |
| Peach | #FBD9C4 |
| Lavender | #DCD2F0 |
| Butter | #FBEFB8 |

Background tints (used when a color is the app background, so text stays readable):

| Duo color | Background tint |
| --- | --- |
| Pink #F8C8DC | #FDE7EF |
| Blue #BFDDF5 | #E4F1FB |
| Mint #C8EBD9 | #E6F6EE |
| Peach #FBD9C4 | #FDEDE3 |
| Lavender #DCD2F0 | #EFEAF9 |
| Butter #FBEFB8 | #FDF7DC |

### 6.3 Color mixing

When two duos match, their group chat takes a new color made by averaging the two duo colors channel by channel: each of red, green and blue = (duo A + duo B) / 2, rounded half up. Pink + blue gives #DCD3E9, "Cotton candy". The mixed color fills the chat header, send button, quick-action chips and the heart on D08; the chat background uses the mix's background tint (6.4) so bubbles stay readable. If both duos chose the same color, the chat uses that color and its tint, and nothing new is unlocked.

### 6.4 Mixed colors and how they unlock

Six duo colors make 15 possible two-color mixes. Each mix has a name, shown on the match screen (D08), in the chat's color-mix pill (D09) and in the background picker (D15).

Unlock rules:

1. When two duos with different colors match, their mix unlocks for all four people as an app background option. D08 shows "New color unlocked" with the mix name; if a person already has that mix, D08 shows the name only.
2. A mix stays unlocked after an unmatch or a dissolved duo, the same as duo colors (6.2, rule 3).
3. Mixes are a second collection on top of the six duo colors: 1 + 6 + 15 = 22 possible backgrounds. D15 shows a "x of 15 mixes" counter, with undiscovered mixes as dashed circles.
4. Mix names are fixed and the same for everyone; users can't rename them.

| Mix | Name | Hex | Background tint | Ink contrast |
| --- | --- | --- | --- | --- |
| Pink + Blue | Cotton candy | #DCD3E9 | #F0EDF6 | 9.3:1 |
| Pink + Mint | Rose quartz | #E0DADB | #F2EFF0 | 9.8:1 |
| Pink + Peach | Peach blossom | #FAD1D0 | #FDECEB | 9.7:1 |
| Pink + Lavender | Orchid | #EACDE6 | #F6EAF4 | 9.2:1 |
| Pink + Butter | Strawberry shortcake | #FADCCA | #FDF0E9 | 10.4:1 |
| Blue + Mint | Sea glass | #C4E4E7 | #E6F4F5 | 10.0:1 |
| Blue + Peach | Morning mist | #DDDBDD | #F1F0F1 | 9.8:1 |
| Blue + Lavender | Periwinkle | #CED8F3 | #EAEFFA | 9.5:1 |
| Blue + Butter | Sage | #DDE6D7 | #F1F4EE | 10.5:1 |
| Mint + Peach | Chamomile | #E2E2CF | #F3F3EB | 10.3:1 |
| Mint + Lavender | Cloud | #D2DFE5 | #ECF2F4 | 9.9:1 |
| Mint + Butter | Honeydew | #E2EDC9 | #F3F7E8 | 11.0:1 |
| Peach + Lavender | Rosewater | #ECD6DA | #F7EEEF | 9.8:1 |
| Peach + Butter | Apricot | #FBE4BE | #FDF4E4 | 10.9:1 |
| Lavender + Butter | Oat milk | #ECE1D4 | #F7F2ED | 10.5:1 |

Order doesn't matter (Blue + Pink is also Cotton candy). Hex values follow the averaging rule in 6.3, so code can compute them, but names come from this table. Background tints move each mix 58% of the way to white, matching the duo-color tints in 6.2. Ink contrast is `color.ink` on the full mix color; every mix passes WCAG AA for all text sizes.

Two mixes come out nearly gray because their colors sit opposite each other: Rose quartz (pink + mint) and Morning mist (blue + peach). They pass contrast but are the least "pastel" of the set; review them on the canvas.

The app has no dark mode in v1.

### 6.5 Sticker look (splash to profile setup)

Bright fills, thick ink outlines and hard shadows with no blur. Source: "App screens (final)", #1, #2 and #6 to #18, on the [sticker canvas](https://claude.ai/artifact/TNh9HrfPZG2zYKDK4A6Jyy). In code: `DdSticker`.

| Token | Value | Use |
| --- | --- | --- |
| `sticker.blue` | #0A50FF | Background, native launch screens (with the heart badge; Android 12 and later show the app icon instead) |
| `sticker.pink` | #FF2E93 | Primary button, logo letters, badge, selected answers, setup progress, cursor |
| `sticker.yellow` | #FFD23F | Logo outline, heart, sparkles |
| `sticker.cream` | #FFF6EC | Secondary button, tagline, sparkles |
| `sticker.ink` | #16172B | Outlines, shadows, button text |
| Button | 56 tall, radius 18, 3 px outline, 4 px shadow | Moves 3 px into its shadow while pressed |
| Focus | The hard shadow turns #FFCC24; the ink outline stays | Keyboard focus on buttons and choices only. Text boxes keep the ink outline and shadow; the cursor and keyboard show where typing goes |
| Text box example text | Shown while empty, hidden while typing there | Comes back if the box is left empty; typing starts on the left |
| Ruler | Cream card, 110 tall, a tick every 13 px, `sticker.pink` needle in the middle, ends faded | Height; big numbers above it, and a ft/cm switch below |
| Selected answer | `sticker.pink` fill with a check mark, or a filled chip | Choices and chips; never color alone for screen readers, which hear the state |

## 7. Typography

Two Google Fonts carry the whole app: Fredoka (rounded, playful) for headings and buttons, Nunito (rounded, highly legible) for everything else. Both are free under the SIL Open Font License.

| Style | Font | Weight | Size / line height (pt) | Use |
| --- | --- | --- | --- | --- |
| Display | Fredoka | 700 | 40 / 44 | "It's a double!" |
| H1 | Fredoka | 600 | 34 / 39 | Large headlines |
| H2 | Fredoka | 600 | 28 / 32 | Onboarding and tab titles |
| H3 | Fredoka | 600 | 24 / 28 | Duo names on cards |
| Title | Fredoka | 600 | 17–20 / 24 | Card titles, chat header, tile values |
| Button | Fredoka | 600 | 18 / 22 | Primary and secondary buttons |
| Logo | Fredoka | 700 | 26 / 30, tracking −0.5 | "double dat" wordmark, all lowercase |
| Body | Nunito | 400 | 16 / 24 | Paragraphs, subtitles |
| Body small | Nunito | 400 | 15 / 21 | Chat bubbles, card descriptions |
| Label | Nunito | 700 | 14 / 20 | Field labels, chips, section labels |
| Caption | Nunito | 600–700 | 13 / 18 | Pronouns, distance, helper text |
| Overline | Nunito | 700 | 12–13 / 16, tracking +0.6, uppercase | "STEP 2 OF 5", "YOU BOTH LOVE" |
| Tab label | Nunito | 700 | 12 / 16 | Bottom tab bar |

Rules:

- Minimum text size is 12 pt; nothing smaller ships.
- Support Dynamic Type (iOS) and font scaling (Android) up to 200%; chips and buttons grow taller and wrap rather than truncate.
- Sentence case everywhere except overlines and the lowercase wordmark.

## 8. Layout, spacing, radius and elevation

Layouts sit on a 4 pt base grid with 24 pt side margins on onboarding screens and 16–20 pt on content-dense screens.

| Token | Value | Use |
| --- | --- | --- |
| `space.1` | 4 pt | Icon-to-text nudge |
| `space.2` | 8 pt | Chip gaps, small stacks |
| `space.3` | 12 pt | Button stacks, avatar to text |
| `space.4` | 16 pt | Card padding, section gaps |
| `space.5` | 20 pt | Content-screen margins |
| `space.6` | 24 pt | Onboarding margins, card-to-card |
| `space.8` | 32 pt | Bottom safe padding above home indicator |
| `radius.sm` | 14 pt | Code tiles, poll bars |
| `radius.md` | 16–18 pt | Inputs, list rows, chat bubbles |
| `radius.lg` | 24–28 pt | Cards, sheets, chat header bottom corners |
| `radius.pill` | 999 | Buttons, chips, toggles, search fields |
| `radius.full` | 50% | Avatars, icon buttons |
| `elevation.1` | 0 2 10 rgba(43,45,66,0.08) | Icon buttons, small floating items |
| `elevation.2` | 0 6 20 rgba(43,45,66,0.07) | Cards, tiles |
| `elevation.3` | 0 10 30 rgba(43,45,66,0.10) | Discover card, tilted duo cards |
| `elevation.glow` | 0 8 20 rgba(244,182,201,0.6) | The heart (like) button only |

Screen anatomy (390 × 844 pt):

- Top safe area 44–48 pt; content starts at 48 pt.
- Onboarding: back button + progress row (44 pt), overline, H2, content, primary button pinned 32 pt above the bottom edge.
- Tabbed screens: title row, content, 76 pt tab bar with a pink 36 × 6 pt pill above the active tab.
- Minimum touch target is 44 × 44 pt for every control.

## 9. Components

Every screen is built from 14 components; specs below are for the default size at 390 pt width. Visual examples of each sit on the canvas's "Components" artboard.

### Buttons

| Variant | Size | Fill / border | Text | States | Use |
| --- | --- | --- | --- | --- | --- |
| Primary | Full width × 56 pt, pill | `color.pink`, no border | Button style, ink | Pressed: scale 0.97 + `color.pink.strong`; disabled: 40% opacity; loading: 3-dot spinner | One per screen: Continue, Next, Create profile |
| Secondary | Full width × 56 pt, pill | White, 2 pt `color.blue` | Button style, ink | Pressed: `color.blue.soft` fill | Alternate path: invite code |
| Social sign-in | Full width × 52 pt, pill | White, 2 pt `color.border` | Nunito 700 16, ink, brand glyph left | Pressed: `color.bg` fill | Apple, Google |
| Mixed (chat) | Auto × 40–56 pt, pill | Duo mix color | Button style or Label, ink | Same as primary | Open chat, Plan a double date, send |
| Text link | Auto × 44 pt hit area | None | Nunito 600–700 14–15, ink, underline on press | — | Log in, Keep browsing |
| Icon button | 44 pt circle | White, `elevation.1` | 20 pt stroke icon | Pressed: `color.pink.soft` | Back, filters, overflow |
| Action button (Discover) | 60 pt circle (pass, save), 76 pt (heart) | White + 2 pt `color.blue`; heart = `color.pink` + glow | 22–30 pt icon | Pressed: scale 0.92 | Pass, invite, save |
| Destructive | Full width × 56 pt, pill | White, 2 pt `color.danger` | Button style, `color.danger` | Pressed: danger at 8% fill | Report, block, unlink, delete |

### Inputs and selection

| Component | Spec | States |
| --- | --- | --- |
| Text input | 48–50 pt tall, `radius.md`, white, 2 pt `color.border`, 16 pt side padding, Nunito 16; label above in Label style | Focus: 2 pt `color.pink.strong`; error: 2 pt `color.danger` + 13 pt message below; disabled: `color.bg` fill |
| Chip (selectable) | 34–38 pt tall, pill, 14 pt side padding, Label style, 8 pt gaps, wraps | Off: white + `color.border`; on: `color.pink` + `color.pink.strong` border (blue pair on S06); always multi-select, aria-pressed |
| Chip (tag) | 34 pt, pill, alternating `color.pink.soft` / `color.blue.soft`, not tappable | — |
| Add chip | Same size, 2 pt dashed `color.border.dashed`, muted text, "+ Add" | Opens a text-entry sheet |
| Toggle | 44 × 26 pt track, 20 pt white knob | Off: #E3D7DD; on: `color.pink.strong`; always inside a full-width row so the whole row toggles |
| Toggle card | Full-width white card, 20 pt radius, title + caption + toggle | On: 2 pt `color.pink.strong` border |
| Color swatch | 46 pt circle, 3 pt ring, `elevation.1` | Selected: ink ring; aria-label = color name |
| Slider | 8 pt track `color.border`, fill `color.blue`, 24 pt white thumb with 3 pt `color.blue.strong` ring | Value shown top-right in Label style |
| Radio row (D12) | 52 pt row, 22 pt circle, Body text | Selected: ink dot inside pink ring |

### Display

| Component | Spec |
| --- | --- |
| Progress bar | 5 equal segments, 6 pt tall, pill, 6 pt gaps; done = `color.pink.strong`, to do = `color.border` |
| Avatar | 36, 42, 50 or 54 pt circle; duo color fill or white; initials or XO in Fredoka 600–700; 2–3 pt white ring; overlapping pairs offset −10 pt |
| Duo card (Discover) | Full width minus 40 pt, `radius.lg`, `elevation.3`; 260 pt photo slot; match % badge top-left; names (H3), distance, pronouns (Caption), 2-line bio, "You both love" tags |
| Tilted duo cards | 132–140 × 170–176 pt, rotated −7° and +7°, duo color fill, avatar pair + name; 60 pt white heart badge where they meet |
| Detail tile | Half width, 20 pt radius, white, overline + Title |
| Poll bar | 48 pt tall, `radius.sm`, soft fill with a strong fill showing vote share; label left, count right |
| Chat bubble | Max 250 pt wide, 10 × 14 pt padding, Body small; yours: your duo color, right, tail corner bottom-right 6 pt; theirs: their color, left, tail bottom-left; sender name in Caption above |
| Icebreaker card | White, 18 pt radius, 2 pt dashed border in the mix color, overline + bold prompt |
| Color-mix pill | White pill: dot + dot = name, Caption |
| Tab bar | 76 pt, white, 1 pt top border; 4 tabs: Discover, Duos, Inbox, Me; active = ink label + pink pill indicator; inactive = muted |
| Bottom sheet | White, 28 pt top radius, 36 × 5 pt grab handle, scrim rgba(43,45,66,0.4) |
| Toast | Ink fill, white Label text, pill, 16 pt from bottom, 3 s |

### Duo components (new in v2)

| Component | Spec |
| --- | --- |
| Duo switcher pill | 40 pt pill: 28 pt white avatar + "with Maya"; selected = duo color fill + 2 pt ink border; unselected = white; sits under the "SWIPING AS" overline on Discover |
| Duo card (management) | Full width, 24 pt radius, duo color fill; avatar pair, duo name (Title) + nickname (Caption), "Background" badge if it is the current background, 3 stat tiles at 65% white |
| Locked duo slot | Same size as a duo card; 2 pt dashed border, 50% white fill, lock icon in a white circle, "Make a third duo" + helper text |
| Veto card | White card, `elevation.2`; duo-name chip, countdown ("23h left") right-aligned, avatar pair + sentence, two half-width buttons: "Veto" (outline) and "I'm in" (duo color) |
| Color unlock hero | 180 pt circle in the new color with an 8 pt white ring and a soft glow; lock-open icon 56 pt; "1 of 3 colors unlocked" progress pill below |
| Background option row | White card row: 44 pt swatch, name (Title), source ("Unlocked by Kat & Maya"), radio; selected = 2 pt ink border |
| Undiscovered swatch | 36 pt circle, #F4F4F6 fill, 2 pt dashed #D9D9DE border; decorative |
| Ink primary button | Same size as primary; `color.ink` fill, white text; used on white screens before any color is unlocked |

## 10. Iconography and imagery

Icons are simple stroke line icons; no emoji appear anywhere in the UI.

- **Style:** 24 × 24 grid, 2 pt stroke (2.2–2.4 for small sizes), round caps and joins, ink color. Recommended set: Lucide (MIT license), which matches the stroke style.
- **Sizes:** 18 pt in chips and tiles, 20 pt in icon buttons, 22 pt in pass/save, 28–30 pt in the heart button and badge.
- **Core set:** back (chevron-left), filters (sliders), heart, x (pass), bookmark (save), calendar, send (arrow-right), more (ellipsis), flag (report), block (circle-slash), bell, settings (gear), lock, check.
- **Brand motifs:** the heart (filled pink or mix color with an ink outline), the four-point sparkle, and the XOXO letters. Sparkles and small hearts in `color.pink.strong`, `color.blue.strong` and lavender float around hero illustrations; at most 5 per screen, decorative and hidden from screen readers.
- **Logo:** two overlapping 12 pt-radius circles (pink, then blue at 85% opacity) beside the lowercase Fredoka 700 wordmark. A heart-based mark is a candidate replacement.
- **Photos:** profile photos fill a 4:3 or 1:1 slot with `object-fit: cover`. Until a photo is added, the slot shows a soft gray tint with a short label. No stock photos of people in the product UI.
- **Illustration:** built from UI shapes (tilted cards, avatars, hearts) rather than drawn people, so no gender or body type is implied.

## 11. Motion and interaction

Motion is soft and quick: things float and settle, nothing bounces hard.

| Moment | Behavior | Duration and easing |
| --- | --- | --- |
| Screen push (onboarding) | Slide in from right, previous fades to 90% | 280 ms, ease-out |
| Bottom sheet | Slide up with scrim fade | 240 ms, ease-out; dismiss by swipe down |
| Button press | Scale to 0.97, fill darkens | 100 ms in, 150 ms out |
| Chip toggle | Fill cross-fades, chip scales 1.04 then back | 160 ms |
| Discover swipe | Card follows the finger, tilts up to 8°; release past 30% of width commits; pass = left, invite = right | 220 ms spring on release |
| Heart tap | Heart pops to 1.2 and back, 3 small hearts float up and fade | 400 ms |
| Match (D08) | The two duo cards slide in from opposite sides and tilt into place; the heart badge pops; the two color dots slide together and blend into the mix color | 900 ms total, staggered |
| Chat open after match | Header color wipes from your color and their color into the mix | 500 ms |
| Progress bar | Next segment fills left to right | 300 ms |
| Splash heart | Two soft pulses, then rest; only the heart moves. Opening the app always shows at least one full loop | 1.1 s loop |
| Splash to the next screen | The splash fades into Welcome, profile setup or the tabs; nothing slides | 450 ms, ease-out |
| Sparkles | Very slight twinkle (5%) and up-and-down drift (1 px) in hero areas, each at its own pace, without turning (Welcome) | 7–9 s loop |

Color unlock (D04): the new color floods outward from the swatch the user picked, the lock icon springs open and sparkles burst once (900 ms). Changing the background in D15 cross-fades the whole app in 300 ms.

All motion respects Reduce Motion: slides become fades, loops stop, and the match screen shows its final state at once.

Gestures: swipe on the Discover card (with the three buttons always available as an alternative), swipe down to close sheets, pull to refresh on Matches and Notifications, long-press a chat bubble for react, reply and report.

## 12. Accessibility

The target is WCAG 2.2 AA on every screen.

- **Contrast:** body text uses ink or muted ink only (both pass 4.5:1 on every background in the palette). Pastels are never used for text. `color.pink.text` and `color.blue.text` are for letters 22 pt bold and larger (3:1 rule).
- **Color is never the only signal:** selected chips also get a border change and `aria-pressed`/selected state; your bubbles sit on the right and theirs on the left with a sender name; vote bars carry a printed count.
- **Touch targets:** 44 × 44 pt minimum, including chips (38 pt tall chips get a 44 pt hit area).
- **Screen readers:** icon-only buttons carry labels ("Back", "Pass", "Invite to a double date", "Save for later", "Send", "Filters"); decorative hearts and sparkles are hidden; duo cards read as one item: "Jess and Priya, she/her and she/they, 2 miles away".
- **Real controls:** every tappable thing is a native button, link, toggle or input, reachable in order by Switch Control and a keyboard.
- **Text scaling:** layouts reflow to 200% text size; nothing truncates mid-word.
- **Motion:** Reduce Motion honored (see Motion).
- **Forms:** every input has a visible label; errors are announced and described in text, not color alone.

## 13. Content and voice

Double Dat sounds like a friend who's excited to set you up: warm, short, a little playful, never cheesy or flirty.

| Do | Don't |
| --- | --- |
| "You two", "your friend", "duo" | "Your boyfriend", "the wife", "his and hers" |
| "It's a double!" | "It's a match, sexy!" |
| "Who would you love to double with?" | "What type of duo are you looking for?" |
| "Orientation (optional)" | Required orientation fields |
| "No duos nearby yet. Try widening your distance." | "No results." |
| "Lock it in" | "Submit" |

Key strings:

- Welcome tagline: "Two Friends. Two Strangers / One Date"
- Welcome buttons: "Create an account" / "Sign in"
- Duo invite: "Your duo goes live as soon as your friend joins."
- Color mix: "Your colors just mixed" / "When you match, your color blends with theirs to make your group chat's color."
- Mix unlocked (D08): "New color unlocked: Cotton candy" / "It's yours to use as your background, too."
- Mix picker (D15): "Mixes" / "3 of 15 mixes" / "Match with a duo in a new color to discover more."
- Preferences lead: "Every pair of friends is welcome here."

Formatting: sentence case; numerals for numbers; "&" between duo names (Kat & Maya); pronouns written with a slash in lowercase (she/her).

## 14. Safety and privacy UX

Safety tools are one tap from every other duo, and sensitive identity details are private unless the user turns them on.

- **Verification:** 18+ check at sign-up and a selfie liveness check before a user can like or message; verified profiles show a small check badge.
- **Two friends, one voice:** a like only counts after the partner's 24-hour veto window; either friend can pause or leave a duo instantly, which hides it everywhere.
- **Identity privacy:** orientation is optional and hidden by default; gender can be hidden with a checkbox in setup and Edit profile (D02), and pronouns are optional. Who someone wants to meet, their age range and what they're looking for are never shown to anyone, duo partners included. Compatibility is applied silently; the app never shows who is paired with whom.
- **Report and block (D12):** from any duo card, duo profile, chat header or long-pressed message. Reasons: seems under 18, fake profile, harassment or hate (including homophobic or transphobic messages), inappropriate content, safety concern, something else. Blocking a person hides every duo they are in, for all of your duos, without notifying them.
- **Chat safety:** messages that look like slurs trigger an "Are you sure?" prompt before sending; the first meetup prompt in the planner suggests a public place.
- **Location:** only approximate distance ("2 mi") is shown, never a map pin or neighborhood. Discover explains why it needs a location before the system prompt appears, asks for an approximate one only, and reads it only while the app is open. Me has "Stop using my location", which deletes it.
- **Data deletion:** the delete button works once someone types "delete". Saying why they're leaving is optional and anonymous. Delete account in Me and settings removes that person; their duos dissolve and their friends keep any unlocked colors.

## 15. Engineering handoff

Tokens below are ready to paste into a Flutter app (primary target) or a React / React Native build; names match the tables above.

### Flutter

```dart
// pubspec: google_fonts
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DD {
  static const bg = Color(0xFFFFF8FB);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF2B2D42);
  static const inkMuted = Color(0xFF5C5F73);
  static const pink = Color(0xFFF8C8DC);
  static const pinkSoft = Color(0xFFFDE7EF);
  static const pinkStrong = Color(0xFFF4B6C9);
  static const blue = Color(0xFFBFDDF5);
  static const blueSoft = Color(0xFFE4F1FB);
  static const blueStrong = Color(0xFFA9D1F0);
  static const lavender = Color(0xFFDCD2E8);
  static const lavenderBg = Color(0xFFF3EEF8);
  static const border = Color(0xFFF1E4EA);
  static const success = Color(0xFF2E7D5B);
  static const danger = Color(0xFFC0392B);

  static Color mix(Color a, Color b) => Color.fromARGB(
        255,
        ((a.red + b.red) / 2).round(),
        ((a.green + b.green) / 2).round(),
        ((a.blue + b.blue) / 2).round(),
      );
}

final ddTheme = ThemeData(
  scaffoldBackgroundColor: DD.bg,
  colorScheme: ColorScheme.light(primary: DD.pink, onPrimary: DD.ink, secondary: DD.blue, onSecondary: DD.ink, surface: DD.surface, onSurface: DD.ink, error: DD.danger),
  textTheme: GoogleFonts.nunitoTextTheme().apply(bodyColor: DD.ink, displayColor: DD.ink).copyWith(
    headlineLarge: GoogleFonts.fredoka(fontSize: 34, fontWeight: FontWeight.w600, height: 1.15),
    headlineMedium: GoogleFonts.fredoka(fontSize: 28, fontWeight: FontWeight.w600, height: 1.15),
    titleLarge: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.nunito(fontSize: 16, height: 1.5),
    labelLarge: GoogleFonts.fredoka(fontSize: 18, fontWeight: FontWeight.w600),
  ),
  filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
    backgroundColor: DD.pink, foregroundColor: DD.ink, minimumSize: const Size.fromHeight(56), shape: const StadiumBorder())),
  inputDecorationTheme: InputDecorationTheme(
    filled: true, fillColor: DD.surface,
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: DD.border, width: 2)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: DD.pinkStrong, width: 2)),
  ),
);
```

### React / CSS

```css
:root {
  --dd-bg: #FFF8FB; --dd-surface: #FFFFFF; --dd-ink: #2B2D42; --dd-ink-muted: #5C5F73;
  --dd-pink: #F8C8DC; --dd-pink-soft: #FDE7EF; --dd-pink-strong: #F4B6C9;
  --dd-blue: #BFDDF5; --dd-blue-soft: #E4F1FB; --dd-blue-strong: #A9D1F0;
  --dd-lavender: #DCD2E8; --dd-lavender-bg: #F3EEF8; --dd-border: #F1E4EA;
  --dd-success: #2E7D5B; --dd-danger: #C0392B;
  --dd-font-display: 'Fredoka', sans-serif; --dd-font-body: 'Nunito', sans-serif;
  --dd-radius-md: 16px; --dd-radius-lg: 24px; --dd-radius-pill: 999px;
  --dd-shadow-card: 0 6px 20px rgba(43,45,66,0.07);
}
```

```ts
export const mixColors = (a: string, b: string) => {
  const p = (h: string) => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
  const x = p(a), y = p(b);
  return '#' + x.map((v, i) => Math.round((v + y[i]) / 2).toString(16).padStart(2, '0')).join('');
};
```

Assets: fonts from Google Fonts (Fredoka 500/600/700, Nunito 400/600/700); icons from Lucide; export logo as SVG plus 1024 pt app icon (the pink heart button on a blue tile, `design/brand/app-icon/app-icon.svg`).

## 16. Assumptions, open questions and dependencies

Assumptions: launch is iOS and Android only; one launch market; English only; users are 18+.

- [ ] Does a dissolved duo's color stay unlocked? (Spec assumes yes.)
- [ ] Should a mix unlock if the match ends in a block or report soon after? (Spec says it stays; consider revoking on block to discourage matching just to collect colors.)
- [ ] Keep or retune the two near-gray mixes, Rose quartz and Morning mist?
- [ ] Maximum duos per person: 3 (current) or more for paid users?
- [ ] Group-hang matching: both duos must opt in, or either?
- [ ] Final name: "Double Dat" vs "Double Date", pending trademark check.
- [ ] Adapt D09–D14 and D16 from the v1 couples screens on the canvas.

Dependencies: backend behavior (veto timer, compatibility rules, color unlocks) as specified in [DD-TDD-001](https://claude.ai/artifact/JTYRJxcbx1Udb9e5YhEQGS).

## 17. Approvals

| Role | Name | Decision | Date |
| --- | --- | --- | --- |
| Author, design and engineering | Katherin |  |  |
| Mobile engineer |  |  |  |
| Accessibility reviewer |  |  |  |

## 18. References

- [Double Dat design canvas](https://claude.ai/artifact/32QhCMBQjC3fus23NcjXsa): "Duos (v2)" page for D01–D08 and D15; "Couples (v1)" page for screens being adapted
- [DD-TDD-001 Backend Infrastructure & Security Design](https://claude.ai/artifact/JTYRJxcbx1Udb9e5YhEQGS)
- WCAG 2.2, level AA (W3C)
- Apple Human Interface Guidelines and Google Material Design 3, for platform conventions (touch targets, safe areas, Dynamic Type)
- Google Fonts: Fredoka, Nunito; Lucide icons

## Appendix A. Glossary

| Term | Meaning |
| --- | --- |
| Duo | Two friends who date together as a pair in the app |
| Swiping as | The duo a user is currently browsing on behalf of |
| Veto window | The 24 hours a partner has to block a like their friend made |
| Match / "It's a double!" | Two duos who both liked each other |
| Unlocked color | A background color earned by creating a duo in that color, or by matching (for a mix) |
| Background tint | The light version of a duo color used as a full-screen background |
| Mixed color (mix) | The average of two duo colors, with a fixed name (6.4); used for a match's group chat and unlocked as a background by the match |
| Group hang | A match setting for a platonic night out with no romantic pairing |

## Appendix B. Changes from version 1.0

| Area | v1.0 (couples) | v2.0 (duos) |
| --- | --- | --- |
| Unit of matching | A couple (two partners) | A duo (two friends); up to 3 per person |
| Onboarding | Account per partner, link partner, couple profile | One personal profile, then make a duo per friend |
| Color | Couple picks a color | App starts white; each duo unlocks its color; background is selectable |
| Liking | Either partner likes | One friend likes, the other can veto for 24 hours |
| Screen IDs | S01–S16 | D01–D16 |
| Tab bar | Discover, Matches, Plans, Us | Discover, Duos, Inbox, Me |
