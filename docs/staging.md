# Staging and deploys

Staging is a hosted Supabase project (`doubledat-staging`, Free plan) with synthetic data only. It is where TestFlight builds and internal testers point. See DD-TDD-001 sections 4 and 14 for why.

## How deploys work

- **Pull requests:** CI tests everything (database, app, Edge Functions, secret scan). Nothing deploys.
- **Merge to `main`:** once every check passes, the `Deploy to staging` job in `.github/workflows/ci.yml`:
  1. lists the migrations staging doesn't have yet (`supabase db push --dry-run`);
  2. applies them (`supabase db push`);
  3. deploys the Edge Functions (`supabase functions deploy`): `push-dispatch`, `attest-device`, `report-alert` and the three `waitlist` ones.
- Seed data never goes to staging. Runs on `main` are never cancelled mid-deploy, and only one deploy runs at a time.
- The job is skipped until the repository variable `STAGING_PROJECT_REF` is set, so CI stays green before setup.

Production deploys only through an approved release tag: see [production.md](production.md).

## One-time setup

Do these in order. Never paste tokens or keys into chat, issues or files in the repo.

1. **Name the project.** In the Supabase dashboard, open the project, then Project Settings > General, and rename it `doubledat-staging`. Note its ref: the 20 letters in the dashboard URL.
2. **Access token for CI.** In Supabase, Account > Access Tokens, create a token named `github-actions-staging`.
3. **GitHub environment.** In the repository, Settings > Environments > New environment `staging`:
   - add the secret `SUPABASE_ACCESS_TOKEN` with the token from step 2;
   - under Deployment branches, allow only `main`.
4. **GitHub variable.** Settings > Secrets and variables > Actions > Variables: add `STAGING_PROJECT_REF` with the ref from step 1. It isn't secret.
5. **First deploy.** Merge to `main` (or re-run the latest `main` CI run). Check that `Deploy to staging` passed.
6. **Function and Vault secrets.** On your Mac, after `supabase login`:

   ```bash
   STAGING_PROJECT_REF=<ref> bash supabase/scripts/staging_setup.sh
   ```

   It shows what it will change and asks first. Run it again any time to replace the push secret.
7. **Sign-in emails.** New accounts and forgotten passwords use a 6-digit code, and hosted projects send a link by default. In the dashboard, Authentication > Emails > Templates, set both **Magic link** and **Confirm signup** to:
   - subject: `Your Double Dat code`
   - body: the contents of `supabase/templates/sign_in_code.html`

   Set **Invite user** (only sent by hand, from the dashboard) to:
   - subject: `You’re invited to Double Dat`
   - body: the contents of `supabase/templates/invite_user.html`

   Their pictures come from `website/public/email/`, so put the website live first.

   Then Authentication > Sign In / Providers > Email:
   - Confirm email: on
   - Secure password change: on
   - Prevent use of leaked passwords: on, if the plan has it
   - Minimum password length: 8
   - Email OTP expiration: 600 seconds
   - Email OTP length: 6
8. **The app.** Copy `.env.staging.example.json` to `.env.staging.json` (gitignored), fill in the URL and the publishable key (Project Settings > API Keys), then:

   ```bash
   flutter run --dart-define-from-file=.env.staging.json
   ```

## Device check (Firebase App Check)

New profiles can be made to require a passed device check (App Attest on iOS, Play Integrity on Android) through the `attest-device` function. It is **off** until Firebase is set up; turn it on only after a real device passes.

1. **Firebase project.** In the Firebase console, create a project (or use the one for push) and register the iOS app (`app.doubledat.doubleDat` bundle ID from Xcode) and the Android app (`app.doubledat.double_dat`).
2. **Providers.** Firebase console > App Check:
   - iOS: register with **App Attest** (needs your Apple team ID). In Xcode, add the **App Attest** capability to the Runner target.
   - Android: register with **Play Integrity**. This needs the app in the Play Console (an internal testing upload is enough) and its SHA-256 signing fingerprint.
   - For simulators and emulators, add a **debug token** under App Check > Apps > Manage debug tokens.
3. **App config.** Fill the `FIREBASE_*` values in `.env.staging.json` from Project settings > General (project number, app IDs, Web API key). Put the debug token in `APP_CHECK_DEBUG_TOKEN` only for simulator builds; release builds ignore it.
4. **Function secrets.** Write a temporary env file outside the repo with `FIREBASE_PROJECT_NUMBER=<number>` and `FIREBASE_APP_IDS=<ios app id>,<android app id>`, then:

   ```bash
   supabase secrets set --remote=<ref> --env-file <that file> --agent no
   ```

5. **Check it, then require it.** Sign up a new test account from a device or a simulator with the debug token, and check the function logs show `attested`. Then turn the requirement on:

   ```bash
   supabase db query --remote=<ref> --agent no --yes "update private.settings set enabled = true, updated_at = now() where key = 'attestation_required'"
   ```

   To turn it off again, run the same with `enabled = false`.

## Report alerts

`report-alert` emails you when someone files a report. Until this is set up, reports are saved and wait.

1. **Postmark:** create a server, and verify the address or domain alerts come from (Sender Signatures). A new account can only send to its own domain until Postmark approves it.
2. **Turn it on.** After the function is deployed, on your Mac, after `supabase login`:

   ```bash
   PROJECT_REF=<ref> bash supabase/scripts/report_alert_setup.sh
   ```

   It asks for the two addresses and the Postmark server token (hidden), and shows what it will change first.
3. **Check it.** File a test report in the app. The email should arrive within a minute. If it doesn't, look at the `report-alert` logs; it keeps trying, at least once an hour.

## Website waitlist

The functions are on staging only to test them. The website never uses staging, and staging accepts no signups: no consent wording is accepted there. Until this is set up, the functions don't start.

1. **Keys of its own.** Use a separate Turnstile widget for staging, and the Postmark server staging already uses for report alerts (or a new one). Never production's keys.
2. **Set it up.** After the functions are deployed, on your Mac, after `supabase login`:

   ```bash
   PROJECT_REF=<ref> bash supabase/scripts/waitlist_setup.sh
   ```

   Accept the suggested website address. You don't need to paste the webhook address into Postmark for staging; copy something else so it leaves your clipboard.
3. **Check the rate limit.** Have your phone's hotspot ready:

   ```bash
   PROJECT_REF=<ref> bash supabase/scripts/waitlist_limit_check.sh
   ```

   It must end with "The limit works." before the waitlist opens ([why](waitlist.md#before-the-functions-go-to-production)).

## Limits to know

- **Email:** without custom SMTP, Supabase sends only a few auth emails an hour, and only to members of your Supabase team. Testers outside the team need Postmark set up as custom SMTP first.
- **Pausing:** Free projects pause after a week without activity. Restore it from the dashboard.
- **Push:** `push-dispatch` runs with `PUSH_DRY_RUN=true`, so notifications are recorded but nothing is sent until Firebase is set up for staging.
- **Data:** synthetic only. Never copy production data here.
