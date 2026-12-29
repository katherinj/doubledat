begin;
create extension if not exists pgtap with schema extensions;

select plan(68);

-- ---------------------------------------------------------------------------
-- Fixtures.
--   Duo A (pink): Ana + Ben   matched with   Duo B (blue): Cal + Dee   -> match AB (open report on it)
--   Duo A                     matched with   Duo C (mint): Eve + Fin   -> match AC
--   Ana has sensitive data, an open invite, colors, a block on Zed, a report she filed and messages in both chats.
-- ---------------------------------------------------------------------------
\set ana '''70000000-0000-0000-0000-000000000001'''
\set ben '''70000000-0000-0000-0000-000000000002'''
\set cal '''70000000-0000-0000-0000-000000000003'''
\set dee '''70000000-0000-0000-0000-000000000004'''
\set eve '''70000000-0000-0000-0000-000000000005'''
\set fin '''70000000-0000-0000-0000-000000000006'''
\set zed '''70000000-0000-0000-0000-000000000009'''
\set ana_again '''70000000-0000-0000-0000-000000000011'''
\set duo_a '''d7000000-0000-0000-0000-00000000000a'''
\set duo_b '''d7000000-0000-0000-0000-00000000000b'''
\set duo_c '''d7000000-0000-0000-0000-00000000000c'''
\set match_ab '''e7000000-0000-0000-0000-0000000000ab'''
\set match_ac '''e7000000-0000-0000-0000-0000000000ac'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"70000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"70000000-0000-0000-0000-000000000009"}'', true); set local role authenticated;'
\set as_dee 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"70000000-0000-0000-0000-000000000004"}'', true); set local role authenticated;'
\set as_anon 'reset role; select set_config(''request.jwt.claims'', null, true); set local role anon;'
\set as_owner 'reset role;'

-- Leftovers from trying the app locally would change the counts below. Rolled back with everything else.
delete from private.account_deletions;
delete from private.deletion_feedback;

insert into auth.users (id, email)
select id, 'erase-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fin, :zed]::uuid[]) with ordinality as t(id, n);

insert into auth.identities (provider_id, user_id, identity_data, provider)
values (:ana, :ana, jsonb_build_object('sub', :ana, 'email', 'erase-1@example.test'), 'email');

insert into auth.sessions (id, user_id) values (gen_random_uuid(), :ana);

insert into auth.one_time_tokens (id, user_id, token_type, token_hash, relates_to)
values (gen_random_uuid(), :ana, 'recovery_token', 'erase-1-token', 'erase-1@example.test');

insert into public.profiles (id, first_name, bio, city) values
  (:ana, 'Ana', 'Loves karaoke', 'Austin'), (:ben, 'Ben', null, null), (:cal, 'Cal', null, null),
  (:dee, 'Dee', null, null), (:eve, 'Eve', null, null), (:fin, 'Fin', null, null), (:zed, 'Zed', null, null);

insert into private.profile_sensitive (user_id, birthdate, orientation) values
  (:ana, '1998-04-01', '{queer}'), (:dee, '1996-02-03', null);

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now()),
  (:duo_c, :eve, :fin, :eve, 'Duo C', 'mint', 'active', now());

insert into public.matches (id, duo_low, duo_high, mix_color) values
  (:match_ab, :duo_a, :duo_b, 'cotton_candy'),
  (:match_ac, :duo_a, :duo_c, 'cotton_candy');

insert into public.unlocked_colors (user_id, color, source_duo) values
  (:ana, 'pink', :duo_a), (:ben, 'pink', :duo_a), (:ana, 'cotton_candy', null), (:ben, 'cotton_candy', null);

insert into public.duo_invites (inviter, code_hash, expires_at) values (:ana, '\x01', now() + interval '1 day');

insert into public.blocks (blocker, blocked) values (:ana, :zed);

insert into public.messages (match_id, sender_id, body) values
  (:match_ab, :ana, 'Ana in AB'), (:match_ac, :ana, 'Ana in AC'), (:match_ab, :dee, 'Dee in AB');

insert into private.reports (reporter, target_type, target_user, target_message, message_body, match_id, reason)
select :ben, 'message', sender_id, id, body, match_id, 'harassment' from public.messages where body = 'Dee in AB';

insert into private.reports (reporter, target_type, target_user, reason) values (:ana, 'person', :zed, 'fake_profile');

-- ---------------------------------------------------------------------------
-- Locks
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'private.audit_log'::regclass),
  'audit_log has row level security enabled and forced');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'private.account_deletions'::regclass),
  'account_deletions has row level security enabled and forced');
select ok(not has_table_privilege('authenticated', 'private.audit_log', 'select,insert,update,delete'),
  'signed-in people have no access to the audit log');
select ok(not has_table_privilege('authenticated', 'private.account_deletions', 'select,insert,update,delete'),
  'signed-in people have no access to the deletion queue');
select ok(not has_function_privilege('anon', 'public.request_account_deletion(text, text)', 'execute'),
  'signed-out callers cannot delete an account');
select ok(not has_function_privilege('anon', 'public.export_my_data()', 'execute'),
  'signed-out callers cannot export data');
select ok(not has_function_privilege('authenticated', 'private.erase_deleted_accounts(timestamptz)', 'execute'),
  'nobody signed in can run the erase job');
select ok(not has_function_privilege('authenticated', 'private.release_sign_in(uuid)', 'execute'),
  'nobody signed in can free an email');

-- ---------------------------------------------------------------------------
-- Feedback is checked before anything is deleted
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'private.deletion_feedback'::regclass),
  'deletion_feedback has row level security enabled and forced');
select ok(not has_table_privilege('authenticated', 'private.deletion_feedback', 'select,insert,update,delete'),
  'signed-in people have no access to deletion feedback');
select columns_are('private', 'deletion_feedback', array['id', 'reason', 'comment', 'month'],
  'feedback has nothing that says whose it was');

:as_ana
select throws_ok($$select public.request_account_deletion('spite')$$, '22023', 'unknown reason',
  'an unknown reason is refused');
select throws_ok($$select public.request_account_deletion('other', repeat('x', 501))$$, '22023', 'comment too long',
  'a comment over 500 characters is refused');

:as_owner
select is((select deleted_at from public.profiles where id = :ana), null, 'a refused deletion changes nothing');

-- ---------------------------------------------------------------------------
-- Requesting deletion takes effect at once
-- ---------------------------------------------------------------------------
:as_ana
select lives_ok($$select public.request_account_deletion('met_someone', '  Thanks!  ')$$,
  'a person can delete their account without signing in again');

:as_owner
select results_eq('select reason, comment, month from private.deletion_feedback',
  $$values ('met_someone', 'Thanks!', date_trunc('month', now())::date)$$,
  'their reason and trimmed comment are kept, with only the month');
select isnt((select deleted_at from public.profiles where id = :ana), null, 'the profile is marked deleted');
select is((select status::text from public.duos where id = :duo_a), 'dissolved', 'their duo dissolves');
select is((select count(*)::int from public.duos where id in (:duo_b, :duo_c) and status = 'active'), 2,
  'the duos they matched with stay active');
select is((select count(*)::int from public.matches where duo_low = :duo_a and status = 'ended' and ended_by = :ana), 2,
  'every match of their duo ends');
select is((select count(*)::int from public.unlocked_colors where user_id = :ben), 2,
  'their duo partner keeps every color');
select is((select count(*)::int from public.messages where sender_id = :ana and deleted_at is null), 0,
  'their messages are hidden from everyone');
select is((select deleted_at from public.messages where body = 'Dee in AB'), null, 'other people''s messages are untouched');
select is((select count(*)::int from private.profile_sensitive where user_id = :ana), 0,
  'birthdate, orientation and location are deleted at once');
select is((select count(*)::int from public.duo_invites where inviter = :ana), 0, 'their open invites stop working');
select is((select count(*)::int from auth.sessions where user_id = :ana), 0, 'they are signed out everywhere');
select ok((select isfinite(banned_until) and banned_until > now() + interval '99 years' from auth.users where id = :ana),
  'they cannot sign back in, with a ban the auth server can read (it cannot read infinity)');
select results_eq(format('select email, phone, encrypted_password from auth.users where id = %L', :ana),
  $$values (null::varchar, null::text, ''::varchar)$$, 'their email, phone and password are gone at once');
select is((select count(*)::int from auth.identities where user_id = :ana), 0, 'their sign-in identities are gone at once');
select is((select count(*)::int from auth.one_time_tokens where user_id = :ana), 0, 'codes already sent stop working');
select lives_ok(format('insert into auth.users (id, email) values (%L, %L)', :ana_again, 'erase-1@example.test'),
  'the same email can sign up again right after deletion');
select lives_ok(format($$insert into auth.identities (provider_id, user_id, identity_data, provider)
  values (%L, %L, '{}', 'email')$$, :ana, :ana_again), 'and so can the same sign-in identity');
select is((select erased_at from private.account_deletions where user_id = :ana), null,
  'the old account still waits for the nightly erase');
select is((select action from private.audit_log where subject = :ana), 'account_deletion_requested',
  'the request is written to the audit log');

:as_ana
select throws_ok('select public.request_account_deletion()', '42501', null, 'a deleted account cannot be deleted twice');
select throws_ok('select public.export_my_data()', '42501', null, 'a deleted account cannot export data');

-- ---------------------------------------------------------------------------
-- The nightly erase job
-- ---------------------------------------------------------------------------
:as_owner
select is(private.erase_deleted_accounts(), 1, 'the erase job erases one pending account');
select is((select body from public.messages where sender_id = :ana), 'Ana in AB',
  'only their message in a chat under open report is kept, until the case closes');
select is((select count(*)::int from public.unlocked_colors where user_id = :ana), 0, 'their colors are erased');
select is((select count(*)::int from public.unlocked_colors where user_id = :ben), 2, 'their partner still keeps every color');
select is((select count(*)::int from public.blocks where blocker = :ana), 0, 'blocks they made are erased');
select results_eq(
  format('select first_name, bio, city, pronouns from public.profiles where id = %L', :ana),
  $$values ('Deleted user', null::text, null::text, '{}'::text[])$$,
  'the profile left behind holds no personal data'
);
select results_eq(
  format('select email, raw_user_meta_data, deleted_at is not null from auth.users where id = %L', :ana),
  $$values (null::varchar, '{}'::jsonb, true)$$,
  'their email is erased from sign-in'
);
select is((select count(*)::int from auth.identities where user_id = :ana), 0, 'their sign-in identities are erased');
select ok((select banned_until > now() + interval '99 years' from auth.users where id = :ana), 'the old account stays banned');
select results_eq(format('select email, banned_until, deleted_at from auth.users where id = %L', :ana_again),
  $$values ('erase-1@example.test'::varchar, null::timestamptz, null::timestamptz)$$,
  'the new account with the same email is untouched');
select is((select reporter from private.reports where target_user = :zed), null,
  'a report they filed stays for review without their name on it');
select isnt((select erased_at from private.account_deletions where user_id = :ana), null, 'the deletion is marked done');
select is((select count(*)::int from private.audit_log where subject = :ana and action = 'account_erased'), 1,
  'the erasure is written to the audit log');
select is(private.erase_deleted_accounts(), 0, 'running the job again erases nothing more');
select throws_ok(format('update private.audit_log set action = %L', 'account_erased'), '42501', 'audit_log is append-only',
  'the audit log cannot be changed');

-- ---------------------------------------------------------------------------
-- Download my data
-- ---------------------------------------------------------------------------
:as_dee
select results_eq(
  $$with e as (select public.export_my_data() as d)
    select d -> 'profile' ->> 'first_name', d -> 'sensitive' ->> 'birthdate', d -> 'messages_sent' -> 0 ->> 'body',
      d -> 'duos' -> 0 ->> 'partner', position('70000000-0000-0000-0000-000000000003' in d::text)
    from e$$,
  $$values ('Dee', '1996-02-03', 'Dee in AB', 'Cal', 0)$$,
  'an export holds the profile, sensitive data, sent messages and duos, naming others only by first name'
);
select lives_ok('select public.export_my_data()', 'a second export the same day works');
select lives_ok('select public.export_my_data()', 'a third export the same day works');
select throws_ok('select public.export_my_data()', '54000', 'too many exports today', 'a fourth export the same day is refused');

:as_zed
select lives_ok($$select public.request_account_deletion(null, '   ')$$, 'a person can delete without saying why');
:as_owner
select is((select count(*)::int from private.deletion_feedback), 1, 'no answer saves no feedback');

-- ---------------------------------------------------------------------------
-- Hidden and reported people wait for the nightly job; suspended people can't delete.
--   Cal: hidden by staff, no open report.  Eve: open report on her.  Fin: open report on his duo.
--   Ben: his only report is closed.        Dee: suspended.
-- ---------------------------------------------------------------------------
insert into private.account_holds (user_id, kind) values (:cal, 'hidden'), (:dee, 'suspended');
update auth.users set banned_until = now() + interval '100 years' where id = :dee;
insert into private.reports (reporter, target_type, target_user, reason) values (:dee, 'person', :eve, 'harassment');
insert into private.reports (reporter, target_type, target_duo, reason) values (:dee, 'duo', :duo_c, 'other');
insert into private.reports (reporter, target_type, target_user, reason, status, closed_at, outcome)
values (:dee, 'person', :ben, 'other', 'closed', now(), 'dismissed');

:as_dee
select throws_ok('select public.request_account_deletion()', '42501', 'account suspended',
  'a suspended person cannot delete their account to free their email');
select set_config('request.jwt.claims', json_build_object('sub', :cal)::text, true);
select lives_ok('select public.request_account_deletion()', 'a hidden person can still delete their account');
select set_config('request.jwt.claims', json_build_object('sub', :eve)::text, true);
select lives_ok('select public.request_account_deletion()', 'so can someone under an open report');
select set_config('request.jwt.claims', json_build_object('sub', :fin)::text, true);
select lives_ok('select public.request_account_deletion()', 'and someone whose duo is under an open report');
select set_config('request.jwt.claims', json_build_object('sub', :ben)::text, true);
select lives_ok('select public.request_account_deletion()', 'and someone whose report is closed');

:as_owner
select is((select count(*)::int from auth.users where id in (:cal, :eve, :fin) and email is not null
    and banned_until > now() + interval '99 years'), 3,
  'hidden and reported people stay banned with their email until the nightly job');
select throws_ok($$insert into auth.users (id, email) values (gen_random_uuid(), 'erase-3@example.test')$$, '23505', null,
  'so nobody can sign up with it yet');
select is((select email from auth.users where id = :ben), null, 'a closed report does not hold an email back');
select private.keep_evidence(:eve, 'test');
select is((select snapshot #>> '{account,email}' from private.evidence where user_id = :eve), 'erase-5@example.test',
  'evidence kept before the nightly job still has the email');
select private.erase_deleted_accounts();
select is((select count(*)::int from auth.users where id in (:cal, :eve, :fin) and email is null), 3,
  'the nightly job then frees it');
select results_eq(format('select email, banned_until > now() + interval ''99 years'' from auth.users where id = %L', :dee),
  $$values ('erase-4@example.test'::varchar, true)$$, 'a suspended person keeps their email and stays banned');

select * from finish();
rollback;
