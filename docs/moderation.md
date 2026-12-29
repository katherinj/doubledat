# Moderation runbook

How to work through reports. Run these in the Supabase dashboard's SQL editor for the project. Nothing here is reachable from the app, and every decision is written to `private.audit_log`.

Aim for under-18 and safety reports the same day, and everything else within 24 hours.

You get an email for each new report, with urgent ones marked, once alerts are set up (`docs/staging.md`). It has only the reason and the report ID, so follow the steps below to see the rest.

## 1. See what's open

```sql
select * from private.report_queue;
```

The most urgent come first. `people` lists who each report is about, with their `user_id`, photos, how many people have open reports about them, and whether they're already hidden. To look at a photo, open Storage > `photos` and follow its `path`.

Someone is hidden automatically after one under-18 report, or open reports from 3 different people.

## 2. Act, if you need to

Replace `USER_ID` and `PHOTO_ID`. Keep notes short, with no personal details: the audit log is permanent.

```sql
select private.review_photo('PHOTO_ID', false);            -- hide a photo
select private.hide_person('USER_ID', 'why');              -- out of Discover; chats still work
select private.suspend_person('USER_ID', 'why');           -- signed out, banned, matches ended
select private.restore_person('USER_ID', 'why');           -- undo a hide or suspension
```

Restoring a suspended person brings their duos back, but not their ended matches.

If someone who is hidden or under an open report deletes their account, their email is kept only until the nightly job at 03:41 UTC. Run `private.keep_evidence` before then if you need the email. After it, they can sign up again with the same email, even if the report is still open or you suspended them after they deleted.

Anyone else's email is erased as soon as they delete their account. Suspended people can't delete theirs.

## 3. Close the report

```sql
select private.close_report('REPORT_ID', 'dismissed', 'why');      -- nothing wrong
select private.close_report('REPORT_ID', 'action_taken', 'why');   -- you did something in step 2
```

Dismissing the last open report about someone lifts an automatic hide. `action_taken` doesn't lift anything, so restore the person yourself if they should come back.

## Change the word filter

Names, bios, cities, custom labels and duo names are refused if they have a word from `private.blocked_terms`. Terms are lower-case letters, and match whole words and their plurals.

```sql
insert into private.blocked_terms (term) values ('the term');
delete from private.blocked_terms where term = 'the term';
select private.text_allowed('some text');   -- try it: true means allowed
```

- Set `anywhere` to true to match inside longer words too, only if no ordinary word contains the term.
- Set `allowed_in_names` to true for a term that is also a real first name.
- Don't add words people use for themselves, such as "queer".
- A new term only stops text saved from then on. To find what's already there:

  ```sql
  select id, first_name, bio, city from public.profiles
  where not private.text_allowed(first_name, true) or not private.text_allowed(bio) or not private.text_allowed(city);
  ```

## If you find child sexual abuse material

US law (18 U.S.C. 2258A) requires a report to [NCMEC's CyberTipline](https://report.cybertip.org/) as soon as reasonably possible, and the reported material must be preserved for a year. Have a lawyer confirm this process before launch.

1. Don't download, copy or share the material.
2. Keep the evidence **before** anything else, because suspending someone deletes their sign-in records:

   ```sql
   select private.keep_evidence('USER_ID', 'why');
   ```

   This copies the account, sign-in records, photos list, chats and reports for one year, and stops the person deleting their photo files. It survives account deletion. Don't delete the files yourself either.
3. Suspend the person, then file the CyberTipline report.
4. Close the report as `action_taken`.

The copy is deleted automatically after a year. The photo files aren't: remove them from Storage then. To keep a copy longer, change `expires_at` in `private.evidence`.

## Look back

```sql
select * from private.audit_log order by id desc limit 50;
```

## See why people delete their accounts

Answers are optional and anonymous, and are deleted after a year.

```sql
select month, coalesce(reason, 'no reason picked') as reason, count(*) from private.deletion_feedback
group by 1, 2 order by 1 desc, 3 desc;

select month, reason, comment from private.deletion_feedback where comment is not null order by month desc;
```
