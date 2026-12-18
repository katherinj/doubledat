# Production and releases

Production is the hosted Supabase project `doubledat-prod`, holding real people's data. Changes reach it only through a release: a tag on `main` that you approve in GitHub (DD-TDD-001 section 14). Staging, which every merge to `main` updates, is in [staging.md](staging.md).

## What a release does

`.github/workflows/release.yml`, started by pushing a tag like `v0.1.0`:

1. **Checks the tag:** it must look like `v1.2.3` and point at a commit in `main`.
2. **Lists what changed** since the last release on the run's page: new migrations, changed functions, commits.
3. **Runs every test again:** the jobs from `ci.yml` and `website.yml`, on that commit.
4. **Waits for your approval** in the `production` environment.
5. **Deploys:** lists the migrations production doesn't have, applies them (`supabase db push`, never the seed), then deploys the Edge Functions.

Only the waitlist functions (`waitlist`, `waitlist-dispatch`, `waitlist-postmark`) go to production until the app launches. Every migration goes, because they apply in order; with their secrets unset, the app's scheduled jobs run and do nothing.

One release runs at a time, and a running one is never cancelled. A newer release waiting to start replaces an older one that is still waiting.

## One-time setup

Do these in order. Never paste tokens or keys into chat, issues or files in the repo.

1. **The project.** In the Supabase dashboard, name the production project `doubledat-prod` (Project Settings > General) and note its ref: the 20 letters in the dashboard URL. Move it to the Pro plan before it holds real people's data: Pro has daily backups (DD-TDD-001 section 15).
2. **Access token.** In Supabase, Account > Access Tokens, create a token named `github-actions-production`. A token works on every project in your account, so it lives only in the `production` environment below. Rotate it every 90 days.
3. **GitHub environment.** In the repository, Settings > Environments > New environment `production`:
   - **Required reviewers:** add yourself. Leave "Prevent self-review" off, or no one can approve.
   - **Deployment branches and tags:** "Selected branches and tags", then add the branch `main` (for previews) and the tag `v*`.
   - **Secret:** `SUPABASE_ACCESS_TOKEN`, with the token from step 2.
   - **Variable:** `PRODUCTION_PROJECT_REF`, with the ref from step 1. Add it here, not as a repository variable.
4. **Close the gap on staging.** In the `staging` environment, under Deployment branches and tags, allow only `main` (as [staging.md](staging.md) says). Without it, a workflow on any branch could use staging's token.
5. **Preview.** Actions > Release > Run workflow, on `main`. Approve it, then open "Preview production migrations": it lists what production doesn't have yet and changes nothing. If it can't connect, check the token and the ref.
6. **First release.** See below. Afterwards, set the environment name the functions report:

   ```bash
   supabase secrets set APP_ENV=production --remote=<ref> --agent no
   ```

Then follow [waitlist.md](waitlist.md#before-opening) to set up the waitlist.

## Releasing

1. Merge what you want to release to `main`, and check its CI passed and staging works.
2. On your Mac, tag the merged commit and push the tag:

   ```bash
   git switch main
   git pull
   git tag -a v0.1.0 -m "Website waitlist"
   git push origin v0.1.0
   ```

3. In Actions, open the Release run. Read "Check the tag and list changes" in the run's summary.
4. Once the tests pass, choose "Review deployments", tick `production`, and approve. To stop, reject it instead; nothing changed.
5. Check that "Deploy to production" passed.

Never move or delete a pushed tag. To release a fix, merge it and tag the next version (`v0.1.1`).

## When a release fails

- **Before approval** (tag or tests): fix it on `main` and tag the next version.
- **During the deploy:** migrations already applied stay applied, and the next run skips them. Fix the cause with a new migration (never edit one that ran), merge it, and release again. To retry without changes, use "Re-run failed jobs"; it asks for approval again.
