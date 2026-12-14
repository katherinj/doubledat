begin;
create extension if not exists pgtap with schema extensions;

select plan(46);

-- ---------------------------------------------------------------------------
-- Fixtures.
--   Duo A: Ana (woman, dates men) + Ben (man, dates women)
--   Duo B: Cal (man, dates women) + Dee (woman, dates men)   -> A and B can like each other
--   Zed: a profile and no duo.
-- ---------------------------------------------------------------------------
\set ana '''90000000-0000-0000-0000-000000000001'''
\set ben '''90000000-0000-0000-0000-000000000002'''
\set cal '''90000000-0000-0000-0000-000000000003'''
\set dee '''90000000-0000-0000-0000-000000000004'''
\set zed '''90000000-0000-0000-0000-000000000009'''
\set duo_a '''d9000000-0000-0000-0000-00000000000a'''
\set duo_b '''d9000000-0000-0000-0000-00000000000b'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', json_build_object(''sub'', ''90000000-0000-0000-0000-000000000001'', ''amr'', json_build_array(json_build_object(''method'', ''otp'', ''timestamp'', extract(epoch from now())::bigint)))::text, true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_dee 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000004"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000009"}'', true); set local role authenticated;'
\set as_server 'reset role; set local role service_role;'
\set as_owner 'reset role;'

-- Keep the local seed out of the way: its duos can't be liked, and its outbox is already sent.
update public.duos set status = 'paused' where status = 'active';
update public.notifications set pushed_at = now() where pushed_at is null;

insert into auth.users (id, email)
select id, 'notifications-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :zed]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name, gender_identity, interested_in) values
  (:ana, 'Ana', '{woman}', '{man}'), (:ben, 'Ben', '{man}', '{woman}'),
  (:cal, 'Cal', '{man}', '{woman}'), (:dee, 'Dee', '{woman}', '{man}'), (:zed, 'Zed', '{man}', '{woman}');

insert into private.profile_sensitive (user_id, birthdate)
select id, (current_date - interval '25 years')::date from unnest(array[:ana, :ben, :cal, :dee, :zed]::uuid[]) as id;

insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved'
from unnest(array[:ana, :ben, :cal, :dee]::uuid[]) as id;

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, null, 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Taco Night', 'blue', 'active', now());

-- ---------------------------------------------------------------------------
-- Locks
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'public.notifications'::regclass),
  'notifications has row level security enabled and forced');
select ok(not has_table_privilege('authenticated', 'public.notifications', 'insert,update,delete'),
  'signed-in people cannot write notifications directly');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'private.device_tokens'::regclass),
  'device tokens have row level security enabled and forced');
select ok(not has_table_privilege('authenticated', 'private.device_tokens', 'select,insert,update,delete'),
  'signed-in people cannot touch device tokens directly');
select ok(not has_function_privilege('authenticated', 'public.claim_push_batch(int)', 'execute'),
  'signed-in people cannot claim pushes');
select ok(not has_function_privilege('authenticated', 'public.finish_push(uuid[], text[])', 'execute'),
  'signed-in people cannot mark pushes sent');
select ok(has_function_privilege('service_role', 'public.claim_push_batch(int)', 'execute'),
  'push-dispatch can claim pushes');
select ok(not has_function_privilege('anon', 'public.register_device(text, text, text)', 'execute'),
  'signed-out callers cannot register a device');

-- ---------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------
:as_ben
select throws_ok($$select public.register_device('tok-ben', 'ios', 'Mars/Olympus')$$, '22023', 'invalid device',
  'an unknown time zone is refused');
select throws_ok($$select public.register_device('tok-ben', 'windows', 'UTC')$$, '22023', 'invalid device',
  'an unknown platform is refused');
select throws_ok($$select public.register_device('', 'ios', 'UTC')$$, '22023', 'invalid device',
  'an empty token is refused');
select lives_ok($$select public.register_device('tok-ben', 'ios', 'America/Chicago')$$, 'a person registers their phone');

:as_cal
select lives_ok($$select public.register_device('tok-shared', 'android', 'UTC')$$, 'Cal registers a phone');
:as_dee
select lives_ok($$select public.register_device('tok-shared', 'android', 'Europe/London')$$,
  'Dee signs in on the same phone');

:as_owner
select results_eq(
  $$select user_id, time_zone from private.device_tokens where token = 'tok-shared'$$,
  format('values (%L::uuid, %L::text)', :dee, 'Europe/London'),
  'a token belongs to whoever registered it last'
);

:as_cal
select lives_ok($$select public.unregister_device('tok-shared')$$, 'unregistering someone else''s token does nothing');
:as_dee
select public.unregister_device('tok-shared');
:as_owner
select is((select count(*)::int from private.device_tokens where token = 'tok-shared'), 0,
  'signing out forgets the device');

-- ---------------------------------------------------------------------------
-- Quiet hours (Ben's phone is on Chicago time: UTC-6 in December)
-- ---------------------------------------------------------------------------
select is(private.after_quiet_hours(:ben, '2026-12-14 05:30+00'), '2026-12-14 14:00+00'::timestamptz,
  'a like at 11:30 PM waits until 8 AM');
select is(private.after_quiet_hours(:ben, '2026-12-14 09:00+00'), '2026-12-14 14:00+00'::timestamptz,
  'a like at 3 AM waits until 8 AM the same morning');
select is(private.after_quiet_hours(:ben, '2026-12-14 16:00+00'), '2026-12-14 16:00+00'::timestamptz,
  'a like at 10 AM goes straight away');
select is(private.after_quiet_hours(:zed, '2026-12-14 23:30+00'), '2026-12-15 08:00+00'::timestamptz,
  'without a device, quiet hours use UTC');

-- ---------------------------------------------------------------------------
-- Likes and vetoes
-- ---------------------------------------------------------------------------
:as_ana
select public.like_duo(:duo_a, :duo_b);
:as_ben
select results_eq(
  $$select kind::text, data ->> 'actor', data ->> 'duo_name', data -> 'names' from public.notifications$$,
  $$values ('like_to_veto', 'Ana', 'Taco Night', '["Cal", "Dee"]'::jsonb)$$,
  'when Ana likes a duo, her friend is asked whether to veto, with names only'
);
:as_ana
select is((select count(*)::int from public.notifications), 0, 'the friend who liked is not notified');
:as_cal
select is((select count(*)::int from public.notifications where user_id = :ben), 0, 'nobody else can read it');
:as_zed
select is((select count(*)::int from public.notifications), 0, 'a stranger sees nothing');

:as_ben
select public.veto_like((select id from public.duo_likes where from_duo = :duo_a and to_duo = :duo_b));
select is((select count(*)::int from public.notifications), 0, 'once decided, the veto prompt goes away');
:as_ana
select results_eq(
  $$select kind::text, data ->> 'actor' from public.notifications$$,
  $$values ('like_vetoed', 'Ben')$$,
  'a veto tells the friend who liked'
);

-- ---------------------------------------------------------------------------
-- A match
-- ---------------------------------------------------------------------------
:as_owner
delete from public.duo_likes where from_duo = :duo_a;
:as_cal
select public.like_duo(:duo_b, :duo_a);
:as_dee
select public.approve_like((select id from public.duo_likes where from_duo = :duo_b));
:as_ana
select public.like_duo(:duo_a, :duo_b);
:as_ben
select public.approve_like((select id from public.duo_likes where from_duo = :duo_a));
select is((select count(*)::int from public.notifications where kind = 'like_to_veto'), 0,
  'an approved like leaves no veto prompt');

:as_owner
set constraints all immediate;
select is((select count(*)::int from public.notifications where kind = 'match' and user_id in (:ana, :ben, :cal, :dee)), 4,
  'a match tells all four people');
select results_eq(
  format($$select data ->> 'duo_name', data -> 'names', data ->> 'mix_color', (data ->> 'new_color')::boolean
    from public.notifications where kind = 'match' and user_id = %L$$, :ana),
  $$values ('Taco Night', '["Cal", "Dee"]'::jsonb, 'cotton_candy', true)$$,
  'each person''s match names the other duo and says the mix is new to them'
);
select is(
  (select data -> 'names' from public.notifications where kind = 'match' and user_id = :cal),
  '["Ana", "Ben"]'::jsonb,
  'the other duo''s people see their side'
);

-- ---------------------------------------------------------------------------
-- Messages
-- ---------------------------------------------------------------------------
:as_ana
select public.send_message((select id from public.matches where duo_low = least(:duo_a::uuid, :duo_b::uuid)), 'Tacos Friday?');
select public.send_message((select id from public.matches where duo_low = least(:duo_a::uuid, :duo_b::uuid)), 'Or trivia');
:as_owner
select results_eq(
  format('select user_id, (data ->> ''count'')::int from public.notifications where kind = ''message'' and match_id = %L order by user_id',
    (select id from public.matches where duo_low = least(:duo_a::uuid, :duo_b::uuid))),
  format('values (%L::uuid, 2), (%L::uuid, 2), (%L::uuid, 2)', :ben, :cal, :dee),
  'messages collapse into one waiting push per chat for each of the other three'
);
select ok(
  not exists (select 1 from public.notifications where kind = 'message' and data::text like '%Tacos Friday%'),
  'a message notification never holds the message text'
);

-- ---------------------------------------------------------------------------
-- Reading
-- ---------------------------------------------------------------------------
:as_dee
select lives_ok(
  format('select public.mark_notifications_read(array[(select id from public.notifications where kind = ''match'' and user_id = %L)])', :ana),
  'marking someone else''s notification read is quietly ignored'
);
:as_owner
select ok((select read_at is null from public.notifications where kind = 'match' and user_id = :ana),
  'and it stays unread');
:as_ben
select public.mark_notifications_read();
select is((select count(*)::int from public.notifications where read_at is null), 0, 'a person marks all of theirs read');

-- ---------------------------------------------------------------------------
-- push-dispatch
-- ---------------------------------------------------------------------------
:as_server
select results_eq(
  'select kind::text, tokens from public.claim_push_batch(100) order by kind',
  $$values ('match', '[{"token": "tok-ben", "platform": "ios"}]'::jsonb),
           ('message', '[{"token": "tok-ben", "platform": "ios"}]'::jsonb)$$,
  'only people with a device are claimed, with their tokens'
);
:as_owner
select is(
  (select count(*)::int from public.notifications where user_id <> :ben and pushed_at is null and kind in ('match', 'message')),
  0,
  'notifications for people without a device are marked done'
);
select ok(
  (select bool_and(push_attempts = 1 and send_after > now()) from public.notifications where user_id = :ben and pushed_at is null),
  'a claim counts an attempt and holds the row back for a retry'
);
:as_server
select is((select count(*)::int from public.claim_push_batch(100)), 0, 'a claimed row is not claimed again straight away');
select lives_ok(
  format($$select public.finish_push(array(select id from public.notifications where user_id = %L), array['tok-ben'])$$, :ben),
  'push-dispatch reports what it sent and which tokens are dead'
);
:as_owner
select is((select count(*)::int from public.notifications where user_id = :ben and pushed_at is null), 0, 'sent rows are marked pushed');
select is((select count(*)::int from private.device_tokens where token = 'tok-ben'), 0, 'dead tokens are forgotten');
select lives_ok('select private.wake_push_dispatch()', 'without push set up in Vault, waking push-dispatch does nothing');

-- ---------------------------------------------------------------------------
-- Endings
-- ---------------------------------------------------------------------------
:as_cal
select public.unmatch((select id from public.matches where duo_low = least(:duo_a::uuid, :duo_b::uuid)));
:as_owner
select is((select count(*)::int from public.notifications where match_id is not null and user_id in (:ana, :ben, :cal, :dee)), 0,
  'an unmatch takes its notifications with it');

:as_ana
select public.request_account_deletion();
:as_owner
select is((select count(*)::int from public.notifications where user_id = :ana), 0, 'account deletion removes my notifications');

select * from finish();
rollback;
