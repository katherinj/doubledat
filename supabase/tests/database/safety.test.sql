begin;
create extension if not exists pgtap with schema extensions;

select plan(47);

-- ---------------------------------------------------------------------------
-- Fixtures.
--   Duo A (pink): Ana + Ben      matched with   Duo B (blue): Cal + Dee         -> match AB
--   Duo G (mint): Ana + Kai      matched with   Duo E (lavender): Ivy + Jay     -> match GE
--   Duo G liked duo B (pending veto) and duo B liked duo G (active).
--   Zed has a profile and no duo. Nobody's profile has dating preferences, so nobody shows in anyone's Discover:
--   the only duos a person "knows" here are ones they matched with.
-- ---------------------------------------------------------------------------
\set ana '''60000000-0000-0000-0000-000000000001'''
\set ben '''60000000-0000-0000-0000-000000000002'''
\set cal '''60000000-0000-0000-0000-000000000003'''
\set dee '''60000000-0000-0000-0000-000000000004'''
\set ivy '''60000000-0000-0000-0000-000000000005'''
\set jay '''60000000-0000-0000-0000-000000000006'''
\set kai '''60000000-0000-0000-0000-000000000007'''
\set zed '''60000000-0000-0000-0000-000000000009'''
\set duo_a '''d6000000-0000-0000-0000-00000000000a'''
\set duo_b '''d6000000-0000-0000-0000-00000000000b'''
\set duo_e '''d6000000-0000-0000-0000-00000000000e'''
\set duo_g '''d6000000-0000-0000-0000-00000000000f'''
\set match_ab '''e6000000-0000-0000-0000-0000000000ab'''
\set match_ge '''e6000000-0000-0000-0000-0000000000fe'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"60000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"60000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"60000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_dee 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"60000000-0000-0000-0000-000000000004"}'', true); set local role authenticated;'
\set as_ivy 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"60000000-0000-0000-0000-000000000005"}'', true); set local role authenticated;'
\set as_kai 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"60000000-0000-0000-0000-000000000007"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"60000000-0000-0000-0000-000000000009"}'', true); set local role authenticated;'
\set as_anon 'reset role; select set_config(''request.jwt.claims'', null, true); set local role anon;'
\set as_owner 'reset role;'

insert into auth.users (id, email)
select id, 'safety-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :ivy, :jay, :kai, :zed]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name) values
  (:ana, 'Ana'), (:ben, 'Ben'), (:cal, 'Cal'), (:dee, 'Dee'), (:ivy, 'Ivy'), (:jay, 'Jay'), (:kai, 'Kai'), (:zed, 'Zed');

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now()),
  (:duo_e, :ivy, :jay, :ivy, 'Duo E', 'lavender', 'active', now()),
  (:duo_g, :ana, :kai, :ana, 'Duo G', 'mint', 'active', now());

insert into public.matches (id, duo_low, duo_high, mix_color) values
  (:match_ab, :duo_a, :duo_b, 'cotton_candy'),
  (:match_ge, :duo_e, :duo_g, 'cotton_candy');

insert into public.duo_likes (from_duo, to_duo, liked_by, status) values
  (:duo_g, :duo_b, :ana, 'pending_veto'),
  (:duo_b, :duo_g, :cal, 'active');

insert into public.unlocked_colors (user_id, color, source_duo) values (:ana, 'mint', :duo_g), (:kai, 'mint', :duo_g);

-- ---------------------------------------------------------------------------
-- Locks
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'private.reports'::regclass),
  'reports has row level security enabled and forced');
select ok(not has_table_privilege('authenticated', 'private.reports', 'select,insert,update,delete'),
  'signed-in people have no access to the reports table');
select ok(not has_function_privilege('anon', 'public.report(text, text, text, text, boolean)', 'execute'),
  'signed-out callers cannot report');
select ok(not has_function_privilege('anon', 'public.leave_duo(uuid)', 'execute'),
  'signed-out callers cannot leave a duo');

-- ---------------------------------------------------------------------------
-- Reporting a duo
-- ---------------------------------------------------------------------------
:as_ana
select lives_ok(format('select public.report(%L, %L, %L, %L)', 'duo', :duo_b, 'harassment', '  They were rude  '),
  'a person can report a duo they matched with');

:as_owner
select results_eq(
  format('select reporter, target_duo, match_id, reason, details, blocked, status from private.reports where target_duo = %L', :duo_b),
  format('values (%L::uuid, %L::uuid, %L::uuid, ''harassment'', ''They were rude'', false, ''open'')', :ana, :duo_b, :match_ab),
  'the report records who, what, the chat it is about and trimmed details, and starts open'
);
select is((select status from public.matches where id = :match_ab), 'active', 'a report without a block leaves the match alone');

:as_cal
select throws_ok('select * from private.reports', '42501', null, 'the reported duo cannot read reports');

:as_cal
select throws_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_e, 'fake_profile'), '22023', null,
  'a duo you have never seen cannot be reported');

:as_ana
select throws_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_a, 'fake_profile'), '22023', null,
  'you cannot report your own duo');
select throws_ok(format('select public.report(%L, %L, %L)', 'duo', 'not-a-uuid', 'fake_profile'), '22023', null,
  'a malformed id is refused');
select throws_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_b, 'rude'), '22023', null,
  'an unknown reason is refused');
select throws_ok(format('select public.report(%L, %L, %L)', 'match', :match_ab, 'other'), '22023', null,
  'an unknown report type is refused');
select throws_ok(format('select public.report(%L, %L, %L, %L)', 'duo', :duo_b, 'other', repeat('x', 1001)), '22023', null,
  'details over 1,000 characters are refused');
select lives_ok(format('select public.report(%L, %L, %L, %L)', 'duo', :duo_b, 'other', repeat('x', 1000)),
  'details of exactly 1,000 characters are fine');

-- ---------------------------------------------------------------------------
-- Reporting a person
-- ---------------------------------------------------------------------------
select lives_ok(format('select public.report(%L, %L, %L)', 'person', :cal, 'safety'),
  'a person in a matched duo can be reported');
select lives_ok(format('select public.report(%L, %L, %L)', 'person', :ben, 'other'),
  'your own duo partner can be reported');
select throws_ok(format('select public.report(%L, %L, %L)', 'person', :ana, 'other'), '22023', null,
  'you cannot report yourself');
select throws_ok(format('select public.report(%L, %L, %L)', 'person', :zed, 'other'), '22023', null,
  'a stranger you have never seen cannot be reported');

:as_owner
select is((select match_id from private.reports where target_user = :cal and target_type = 'person'), :match_ab::uuid,
  'a report about a person links the chat you share with them');

-- ---------------------------------------------------------------------------
-- Reporting a message
-- ---------------------------------------------------------------------------
:as_cal
select id from public.send_message(:match_ab, 'Something nasty') \gset cal_msg_
:as_ana
select id from public.send_message(:match_ab, 'My own words') \gset ana_msg_

select lives_ok(format('select public.report(%L, %L, %L)', 'message', :'cal_msg_id', 'harassment'),
  'a member can report a message someone else sent in their chat');
select throws_ok(format('select public.report(%L, %L, %L)', 'message', :'ana_msg_id', 'harassment'), '22023', null,
  'you cannot report your own message');
select throws_ok(format('select public.report(%L, %L, %L)', 'message', '12abc', 'harassment'), '22023', null,
  'a malformed message id is refused');

:as_ivy
select throws_ok(format('select public.report(%L, %L, %L)', 'message', :'cal_msg_id', 'harassment'), '22023', null,
  'someone outside the chat cannot report its messages');

:as_owner
select results_eq(
  format('select target_user, message_body, match_id from private.reports where target_message = %s', :'cal_msg_id'),
  format('values (%L::uuid, ''Something nasty'', %L::uuid)', :cal, :match_ab),
  'a message report keeps the sender and a copy of the message as it was'
);

-- ---------------------------------------------------------------------------
-- Rate limit: 10 reports a day
-- ---------------------------------------------------------------------------
:as_dee
select is((select count(*)::int from (select public.report('duo', :duo_a, 'other') from generate_series(1, 10)) as t), 10,
  'ten reports in a day are accepted');
select throws_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_a, 'other'), '54000', null,
  'the eleventh report in a day is refused');

-- ---------------------------------------------------------------------------
-- Leaving a duo
-- ---------------------------------------------------------------------------
:as_zed
select throws_ok(format('select public.leave_duo(%L)', :duo_g), '42501', null, 'an outsider cannot dissolve a duo');

:as_kai
select lives_ok(format('select public.leave_duo(%L)', :duo_g), 'either member can leave a duo');

:as_owner
select is((select status::text from public.duos where id = :duo_g), 'dissolved', 'leaving dissolves the duo for both');
select is((select status from public.matches where id = :match_ge), 'ended', 'leaving ends the duo''s matches for everyone');
select is((select ended_by from public.matches where id = :match_ge), :kai::uuid, 'the match records who ended it');
select is((select count(*)::int from public.duo_likes where :duo_g in (from_duo, to_duo) and status = 'expired'), 2,
  'the duo''s open likes expire, both the ones it made and the ones it got');
select is((select count(*)::int from public.unlocked_colors where color = 'mint' and user_id in (:ana, :kai)), 2,
  'both people keep the duo''s color');
select is((select status::text from public.duos where id = :duo_a), 'active', 'Ana''s other duo is untouched');

:as_ana
select is((select count(*)::int from public.matches where id = :match_ge), 0, 'the ended match no longer shows');
select throws_ok(format('select public.leave_duo(%L)', :duo_g), '42501', null, 'a dissolved duo cannot be left again');

-- ---------------------------------------------------------------------------
-- Report and block in one go
-- ---------------------------------------------------------------------------
:as_ivy
select lives_ok(format('select public.report(%L, %L, %L, null, true)', 'duo', :duo_g, 'safety'),
  'a duo can still be reported after it left the match, and blocked at the same time');

:as_owner
select is((select count(*)::int from public.blocks where blocker = :ivy and blocked in (:ana, :kai)), 2,
  'blocking a reported duo blocks both of its people');
select is((select blocked from private.reports where reporter = :ivy), true, 'the report notes that it came with a block');

-- ---------------------------------------------------------------------------
-- block_user now dissolves a shared duo the same way leave_duo does
-- ---------------------------------------------------------------------------
:as_ben
select lives_ok(format('select public.block_user(%L)', :ana), 'a person can block their own duo partner');

:as_owner
select is((select status::text from public.duos where id = :duo_a), 'dissolved', 'blocking your partner dissolves the duo');
select is((select status from public.matches where id = :match_ab), 'ended',
  'and its matches end, instead of staying open with one person gone');

-- ---------------------------------------------------------------------------
-- Retention: an open report keeps the ended chat past 30 days
-- ---------------------------------------------------------------------------
update public.matches set ended_at = now() - interval '31 days' where id = :match_ab;
select is(private.purge_ended_chats(), 0, 'a reported chat is not purged while its report is open');
select is((select count(*)::int from public.messages where match_id = :match_ab), 2, 'its messages are all still there');

update private.reports set status = 'closed', closed_at = now() where match_id = :match_ab;
select is(private.purge_ended_chats(), 2, 'once every report about it is closed, the chat is purged');
select is((select message_body from private.reports where target_type = 'message' and target_message is null),
  'Something nasty', 'a message report keeps its copy of the words after the message itself is purged');

select * from finish();
rollback;
