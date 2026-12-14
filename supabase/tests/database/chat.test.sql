begin;
create extension if not exists pgtap with schema extensions;

select plan(38);

-- ---------------------------------------------------------------------------
-- Fixtures.
--   Duo A (pink): Ana + Ben     matched with     Duo B (blue): Cal + Dee   -> match AB
--   Duo E (lavender): Ivy + Jay, matched with nobody. Zed has a profile and no duo.
-- ---------------------------------------------------------------------------
\set ana '''50000000-0000-0000-0000-000000000001'''
\set ben '''50000000-0000-0000-0000-000000000002'''
\set cal '''50000000-0000-0000-0000-000000000003'''
\set dee '''50000000-0000-0000-0000-000000000004'''
\set ivy '''50000000-0000-0000-0000-000000000005'''
\set jay '''50000000-0000-0000-0000-000000000006'''
\set zed '''50000000-0000-0000-0000-000000000009'''
\set duo_a '''d5000000-0000-0000-0000-00000000000a'''
\set duo_b '''d5000000-0000-0000-0000-00000000000b'''
\set duo_e '''d5000000-0000-0000-0000-00000000000e'''
\set match_ab '''e5000000-0000-0000-0000-0000000000ab'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"50000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"50000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"50000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_dee 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"50000000-0000-0000-0000-000000000004"}'', true); set local role authenticated;'
\set as_ivy 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"50000000-0000-0000-0000-000000000005"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"50000000-0000-0000-0000-000000000009"}'', true); set local role authenticated;'
\set as_anon 'reset role; select set_config(''request.jwt.claims'', null, true); set local role anon;'
\set as_owner 'reset role;'

insert into auth.users (id, email)
select id, 'chat-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :ivy, :jay, :zed]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name) values
  (:ana, 'Ana'), (:ben, 'Ben'), (:cal, 'Cal'), (:dee, 'Dee'), (:ivy, 'Ivy'), (:jay, 'Jay'), (:zed, 'Zed');

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now()),
  (:duo_e, :ivy, :jay, :ivy, 'Duo E', 'lavender', 'active', now());

insert into public.matches (id, duo_low, duo_high, mix_color) values (:match_ab, :duo_a, :duo_b, 'cotton_candy');

-- ---------------------------------------------------------------------------
-- Table locks
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'public.messages'::regclass),
  'messages has row level security enabled and forced');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'public.chat_reads'::regclass),
  'chat_reads has row level security enabled and forced');
select ok(exists (
  select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'messages'
), 'new messages are published to Realtime');

-- ---------------------------------------------------------------------------
-- Sending
-- ---------------------------------------------------------------------------
:as_anon
select throws_ok(format('select public.send_message(%L, %L)', :match_ab, 'hi'), '42501', null,
  'signed-out callers cannot send');

:as_ana
select is((select body from public.send_message(:match_ab, '  Trivia on Saturday?  ')), 'Trivia on Saturday?',
  'a member can send, and the message is trimmed');
select throws_ok(format('select public.send_message(%L, %L)', :match_ab, '   '), '22023', null,
  'an empty message is refused');
select throws_ok(format('select public.send_message(%L, %L)', :match_ab, repeat('x', 2001)), '22023', null,
  'a message over 2,000 characters is refused');
select lives_ok(format('select public.send_message(%L, %L)', :match_ab, repeat('x', 2000)),
  'a message of exactly 2,000 characters is fine');
select throws_ok(
  format('insert into public.messages (match_id, sender_id, body) values (%L, %L, %L)', :match_ab, :ana, 'direct'),
  '42501', null, 'members cannot insert messages directly');
select throws_ok('update public.messages set body = ''edited''', '42501', null, 'members cannot edit messages');
select throws_ok('delete from public.messages', '42501', null, 'members cannot delete messages');

:as_cal
select lives_ok(format('select public.send_message(%L, %L)', :match_ab, 'We are so in'),
  'a member of the other duo can send too');

:as_ivy
select throws_ok(format('select public.send_message(%L, %L)', :match_ab, 'hello?'), '42501', 'match not found',
  'someone outside the match cannot send');

:as_zed
select throws_ok(format('select public.send_message(%L, %L)', gen_random_uuid(), 'hello?'), '42501', 'match not found',
  'a made-up match id says not found');

-- ---------------------------------------------------------------------------
-- Reading
-- ---------------------------------------------------------------------------
:as_ben
select is((select count(*)::int from public.messages), 3, 'the sender''s duo partner reads every message');
:as_dee
select is((select count(*)::int from public.messages), 3, 'the other duo reads every message');
:as_ivy
select is((select count(*)::int from public.messages), 0, 'someone outside the match reads nothing');
:as_zed
select is((select count(*)::int from public.messages), 0, 'a stranger reads nothing');
:as_anon
select throws_ok('select count(*) from public.messages', '42501', null, 'signed-out callers cannot read messages');

-- ---------------------------------------------------------------------------
-- Unread counts and read markers
-- ---------------------------------------------------------------------------
:as_ana
select is((select unread_count from public.my_chats() where match_id = :match_ab), 1,
  'my own messages never count as unread; the other duo''s reply does');
select is((select last_body from public.my_chats() where match_id = :match_ab), 'We are so in',
  'my_chats shows the newest message');

:as_dee
select is((select unread_count from public.my_chats() where match_id = :match_ab), 3,
  'someone who hasn''t opened the chat has everything unread');
select lives_ok(format('select public.mark_chat_read(%L, 9223372036854775807)', :match_ab),
  'marking read past the newest message is fine');
select is((select unread_count from public.my_chats() where match_id = :match_ab), 0,
  'after reading, nothing is unread');
select is((select last_read_message_id from public.chat_reads where match_id = :match_ab),
  (select max(id) from public.messages), 'the read marker stops at the newest message');
select lives_ok(format('select public.mark_chat_read(%L, 0)', :match_ab), 'marking an older point is accepted');
select is((select unread_count from public.my_chats() where match_id = :match_ab), 0, '...and never moves backwards');

:as_ana
select is((select count(*)::int from public.chat_reads), 1, 'people see only their own read markers');

:as_ivy
select throws_ok(format('select public.mark_chat_read(%L, 1)', :match_ab), '42501', 'match not found',
  'someone outside the match cannot mark it read');
select is((select count(*)::int from public.my_chats()), 0, 'someone outside the match has no chats');

-- ---------------------------------------------------------------------------
-- Rate limit: 30 messages a minute per person
-- ---------------------------------------------------------------------------
:as_ben
select lives_ok(format('select public.send_message(%L, %L) from generate_series(1, 30)', :match_ab, 'spam'),
  'a person can send 30 messages in a minute');
select throws_ok(format('select public.send_message(%L, %L)', :match_ab, 'one more'), '54000', null,
  'the 31st message in a minute is refused');

-- ---------------------------------------------------------------------------
-- Unmatch hides the chat at once; it's deleted 30 days later
-- ---------------------------------------------------------------------------
:as_cal
select public.unmatch(:match_ab);
:as_ana
select is((select count(*)::int from public.messages), 0, 'after an unmatch nobody can read the chat');
select throws_ok(format('select public.send_message(%L, %L)', :match_ab, 'still there?'), '42501', 'match not found',
  'nobody can send to an ended match');

:as_owner
select is(private.purge_ended_chats(now() + interval '29 days'), 0, 'an ended chat is kept for 30 days');
select is(private.purge_ended_chats(now() + interval '31 days'), 33, 'after 30 days the ended chat''s messages are deleted');
select is((select count(*)::int from public.messages where match_id = :match_ab), 0, '...all of them');
select is((select count(*)::int from public.chat_reads where match_id = :match_ab), 0, '...and its read markers');

select * from finish();
rollback;
