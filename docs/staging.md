# Staging and deploys

Staging is a hosted Supabase project (`doubledat-staging`, Free plan) with synthetic data only. It is where TestFlight builds and internal testers point. See DD-TDD-001 sections 4 and 14 for why.

## How deploys work

- **Pull requests:** CI tests everything (database, app, Edge Functions, secret scan). Nothing deploys.
- **Merge to `main`:** once every check passes, the `Deploy to staging` job in `.github/workflows/ci.yml`:
  1. lists the migrations staging doesn't have yet (`supabase db push --dry-run`);
  2. applies them (`supabase db push`);
  3. deploys `push-dispatch` (`supabase functions deploy`).
- Seed data never goes to staging. Runs on `main` are never cancelled mid-deploy, and only one deploy runs at a time.
- The job is skipped until the repository variable `STAGING_PROJECT_REF` is set, so CI stays green before setup.

Production comes later (Pro plan, release tag with manual approval); it is not set up yet.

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
7. **Sign-in emails.** The app signs in with a 6-digit code, and hosted projects send a link by default. In the dashboard, Authentication > Emails > Templates, set both **Magic link** and **Confirm signup** to:
   - subject: `Your Double Dat code`
   - body: the contents of `supabase/templates/sign_in_code.html`

   Then Authentication > Sign In / Providers > Email: check the email OTP length is 6.
8. **The app.** Copy `.env.staging.example.json` to `.env.staging.json` (gitignored), fill in the URL and the publishable key (Project Settings > API Keys), then:

   ```bash
   flutter run --dart-define-from-file=.env.staging.json
   ```

## Limits to know

- **Email:** without custom SMTP, Supabase sends only a few auth emails an hour, and only to members of your Supabase team. Testers outside the team need Postmark set up as custom SMTP first.
- **Pausing:** Free projects pause after a week without activity. Restore it from the dashboard.
- **Push:** `push-dispatch` runs with `PUSH_DRY_RUN=true`, so notifications are recorded but nothing is sent until Firebase is set up for staging.
- **Data:** synthetic only. Never copy production data here.
