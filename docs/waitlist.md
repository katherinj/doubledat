# Website waitlist

How signups from the doubledat.co form are received and stored. **The waitlist is closed.** The database, three Edge Functions and the website's side exist, but the functions run on staging only, the website is built without them, and no email goes out.

## How it works

- Tables are in `private`. The app, visitors and the `service_role` API key can't read them.
- `public.join_waitlist` saves one signup. Only the service role may call it. It returns nothing, so its caller can't tell whether an address was already on the list.
- Every answer is checked again in the database. The choices must match `website/src/waitlist-locations.ts` and `website/src/content.ts`; `website/src/waitlist-database.test.ts` fails if they don't.

| When an address signs up again and is | Then |
| --- | --- |
| `pending` | After 10 minutes the new answers replace the old ones and get a new email, 5 requests at most |
| `confirmed` | Nothing changes |
| `unsubscribed` | It starts again as `pending` |
| `suppressed` (bounced, or our email was reported as spam) | Nothing changes |

## The `waitlist` function

Visitors have no account, so anyone can call it. Before saving a signup, it checks in this order:

1. The request comes from an origin in `WAITLIST_ORIGINS`, and is JSON of at most 8 KB with exactly the expected fields.
2. The network is within its hourly limit for requests.
3. Cloudflare Turnstile accepts the token, for our hostname and the action `waitlist`.
4. The network is within its hourly limit for signups.

It also takes `{"action": "confirm", "token": "…"}` and `{"action": "leave", "token": "…"}` from the links in the email. These pass the first two checks only: the token can't be guessed.

| Answer | Meaning |
| --- | --- |
| 200 | The link worked, now or before |
| 202 | Received. The same whether the address is new, already on the list or blocked |
| 400, 405, 415 | The request is wrong |
| 403 | Another origin, or the bot check failed: get a new token |
| 410 | The link is unknown, expired or was replaced by a newer email |
| 429 | Over the network's limit |
| 502 | Turnstile or the database is unavailable: try again with a new token |

Logs and Sentry get fixed words such as `accepted`, never an address, answer or token. Network addresses are never stored: counters use a keyed hash that changes daily, and are deleted within about two hours.

| Setting (Edge Function secret) | What it is |
| --- | --- |
| `TURNSTILE_SECRET_KEY` | Turnstile's secret key. Cloudflare's test keys are refused on a hosted project |
| `WAITLIST_ORIGINS` | Website origins, comma-separated, `https` only on a hosted project |
| `WAITLIST_TRIES_PER_HOUR` | Optional, requests per network, 100 by default |
| `WAITLIST_SIGNUPS_PER_HOUR` | Optional, signups per network, 20 by default. Raise it for a campus event |

The function doesn't start while a required setting is missing.

## Confirmation emails

A signup puts an email in `private.waitlist_emails` and wakes `waitlist-dispatch`, which sends up to 50 at a time through Postmark. At most 500 go out in an hour; the rest wait. One that fails is tried again after 2, 10, 50, then 60 minutes, 8 times in all. If Postmark took an email but its answer was lost, the person can get it twice.

- **Confirm link:** works for 7 days, and only for the answers it was sent for.
- **Leave link:** works for as long as we remember the address, so keep telling people to use it.
- Opening `/waitlist/confirm/#token` automatically posts the token to the waitlist function. A GET alone cannot confirm a signup, but an email scanner that follows the full link and runs JavaScript can. Only a successful response shows “You’re on the list!” and a button to share the public homepage. A temporary failure offers a manual retry.
- Opening `/waitlist/leave/#token` still requires pressing “Leave the list” before the page submits the token.
- New links are made for every attempt, and only their hashes are stored.
- The email never repeats what was typed into the form: anyone can enter anyone's address.

| Setting (Edge Function secret) | What it is |
| --- | --- |
| `WAITLIST_DISPATCH_SECRET` | Shared with the database, at least 32 characters |
| `WAITLIST_SITE_URL` | Where the links point, such as `https://doubledat.co` |
| `WAITLIST_FROM` | An address Postmark has verified |
| `POSTMARK_SERVER_TOKEN` | The same one `report-alert` uses |
| `WAITLIST_DRY_RUN` | `true` marks emails as sent without sending them. Refused when `APP_ENV` is `production` |

The database needs the function's URL and the same shared secret in Vault: `waitlist_dispatch_url` and `waitlist_dispatch_secret`. Without them, emails wait.

## Bounces, spam complaints and opt-outs

Postmark reports these to `waitlist-postmark`, which erases the address. After a permanent bounce or a spam complaint, the address can't join again for 12 months. After an opt-out it can. Temporary bounces change nothing.

Postmark doesn't sign its webhooks, so it uses a username and password: `WAITLIST_POSTMARK_USER` and `WAITLIST_POSTMARK_PASSWORD` (at least 32 characters). They go in the webhook's URL at Postmark, so treat that URL as a secret. Turn on the Bounce, Spam Complaint and Subscription Change webhooks for every message stream the waitlist uses.

A problem on our side gets a 502, which Postmark retries for about an hour. A wrong password gets a 401, which it doesn't: those reports are lost, so check Postmark after changing it.

## Before opening

Do these in order. Opening means collecting real people's data, so it needs a production project: staging holds made-up data only.

1. **Set up production releases** and make the first one ([production.md](production.md)). It applies every migration and deploys the three functions, and the project moves to the Pro plan.
2. **Set `APP_ENV`** to `production` in its Edge Function secrets (same page).
3. **Check the open privacy notice** (`openPrivacy` in `website/src/content.ts`) still matches what we do, and that `privacy@doubledat.co` receives mail.
4. **Accept the wording.** In one change, set `consentVersion` in `website/src/content.ts` to the release date, and add a migration that inserts that version in `private.waitlist_notices` with `accepted` set to true and the same date as `privacy_updated_on`. Until then the database refuses every signup.
5. **Cloudflare Turnstile:** add a widget in Managed mode for `doubledat.co`. Keep its secret key for the next step.
6. **Postmark:** verify the address the emails come from, and get the account approved for sending to anyone.
7. **Run the setup script for production** on your Mac, after `supabase login` (the limit check below must have passed):

   ```bash
   PROJECT_REF=<ref> bash supabase/scripts/waitlist_setup.sh
   ```

   It asks for the two keys and the sender address, shows what it will change, and creates the hash key if there is none. It then puts the webhook address for Postmark on your clipboard. That address holds a password: paste it into Postmark, then copy something else.
8. **Turn on the website:** set `VITE_WAITLIST_URL` (`https://<ref>.supabase.co/functions/v1/waitlist`) and `VITE_TURNSTILE_SITE_KEY` as Cloudflare build variables, and rebuild.
9. **Try it with your own address:** join, confirm, leave. Then send a test from Postmark's webhook page.

## Before the functions go to production

Done on 2026-12-17: the check passed on staging. Run it again if the functions or Supabase's gateway change ([steps](staging.md#website-waitlist)). The limits trust the `cf-connecting-ip` header to be set by Cloudflare in front of Supabase, which Supabase doesn't document. The check shows that making the header up doesn't get around the limit, and that two networks have separate limits.

## How long data is kept

`private.purge_waitlist` runs daily. The privacy notice must say the same.

| Status | Deleted |
| --- | --- |
| `pending` | 14 days after the last request |
| `confirmed` | 12 months after the last request, or 30 days after the launch email if sooner |
| `unsubscribed`, `suppressed` | Address and answers at once; the keyed hash and dates after 12 months |

## The hash key

An address is recognized by a hash made with the Vault secret `waitlist_email_key`. Without the secret nobody can join. The setup script makes one if there is none. To make it by hand, once per project, in that project's SQL editor:

```sql
select vault.create_secret(encode(extensions.gen_random_bytes(32), 'hex'), 'waitlist_email_key');
```

Never change it: every address would look new, including people who left.

## Changing the wording or choices

- **Wording:** add a row to `private.waitlist_notices` in a new migration, with the privacy notice's date, and set `accepted` to false on versions no longer shown. Set `consentVersion` in `website/src/content.ts` to it. A signup needs an accepted version, and none is accepted yet: the current privacy notice says the waitlist is closed.
- **Cities:** add a row to `private.waitlist_cities` in a new migration. Never rename a code; it is saved with signups. In `website/src/waitlist-locations.ts`, keep each state's list alphabetical, with "Other city" last.
- **How people heard about us:** in a new migration, allow the new code in both the `referral_source` check on `private.waitlist_signups` and the list in `public.join_waitlist`.

Release the database change to production before merging the website change. The website deploys as soon as it is merged, and the database refuses choices it doesn't know, so the person wouldn't be signed up.

Put `waitlist` in the migration's file name, so CI compares it with the website.

## Test it

`supabase test db` runs the database tests. They can't run two signups or senders at once, so a script does. It only connects to this machine:

```bash
bash supabase/scripts/waitlist_race_test.sh 54322
```
