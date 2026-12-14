begin;
create extension if not exists pgtap with schema extensions;

select plan(50);

-- ---------------------------------------------------------------------------
-- Fixtures (all 25 years old, ages fixed relative to today).
--   Duo A (pink):     Ana (woman, dates men) + Ben (man, dates women)
--   Duo B (blue):     Cal (man, dates women) + Dee (woman, dates men)
--   Duo E (lavender): Ivy (woman, dates men) + Jay (man, dates women)
--   Duo F (pink):     Kim (man, dates women) + Lee (woman, dates men)
--   Zed: has a profile, no duo (a stranger to everyone).
-- ---------------------------------------------------------------------------
\set ana '''30000000-0000-0000-0000-000000000001'''
\set ben '''30000000-0000-0000-0000-000000000002'''
\set cal '''30000000-0000-0000-0000-000000000003'''
\set dee '''30000000-0000-0000-0000-000000000004'''
\set ivy '''30000000-0000-0000-0000-000000000005'''
\set jay '''30000000-0000-0000-0000-000000000006'''
\set kim '''30000000-0000-0000-0000-000000000007'''
\set lee '''30000000-0000-0000-0000-000000000008'''
\set zed '''30000000-0000-0000-0000-000000000009'''
\set duo_a '''d3000000-0000-0000-0000-00000000000a'''
\set duo_b '''d3000000-0000-0000-0000-00000000000b'''
\set duo_e '''d3000000-0000-0000-0000-00000000000e'''
\set duo_f '''d3000000-0000-0000-0000-00000000000f'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_ivy 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000005"}'', true); set local role authenticated;'
\set as_jay 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000006"}'', true); set local role authenticated;'
\set as_kim 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000007"}'', true); set local role authenticated;'
\set as_lee 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000008"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"30000000-0000-0000-0000-000000000009"}'', true); set local role authenticated;'
\set as_owner 'reset role;'

insert into auth.users (id, email)
select id, 'likes-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :ivy, :jay, :kim, :lee, :zed]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name, gender_identity, interested_in) values
  (:ana, 'Ana', '{woman}', '{man}'), (:ben, 'Ben', '{man}', '{woman}'),
  (:cal, 'Cal', '{man}', '{woman}'), (:dee, 'Dee', '{woman}', '{man}'),
  (:ivy, 'Ivy', '{woman}', '{man}'), (:jay, 'Jay', '{man}', '{woman}'),
  (:kim, 'Kim', '{man}', '{woman}'), (:lee, 'Lee', '{woman}', '{man}'),
  (:zed, 'Zed', '{man}', '{woman}');

-- Discover shows only duos whose people both have an approved photo.
insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved' from public.profiles
where not exists (select 1 from public.photos as ph where ph.user_id = profiles.id);

insert into private.profile_sensitive (user_id, birthdate)
select id, (current_date - interval '25 years')::date
from unnest(array[:ana, :ben, :cal, :dee, :ivy, :jay, :kim, :lee, :zed]::uuid[]) as id;

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now()),
  (:duo_e, :ivy, :jay, :ivy, 'Duo E', 'lavender', 'active', now()),
  (:duo_f, :kim, :lee, :kim, 'Duo F', 'pink', 'active', now());

-- ---------------------------------------------------------------------------
-- Lockdown: every write goes through an RPC.
-- ---------------------------------------------------------------------------
:as_ana
select throws_ok(format('insert into public.duo_likes (from_duo, to_duo, liked_by) values (%L, %L, %L)', :duo_a, :duo_b, :ana),
  '42501', null, 'likes cannot be inserted directly');
select throws_ok(format('insert into public.matches (duo_low, duo_high, mix_color) values (%L, %L, %L)', :duo_a, :duo_b, 'cotton_candy'),
  '42501', null, 'matches cannot be inserted directly');
select throws_ok(format('insert into public.blocks (blocker, blocked) values (%L, %L)', :ana, :zed),
  '42501', null, 'blocks cannot be inserted directly');
select throws_ok('update public.duo_likes set status = ''active''', '42501', null, 'likes cannot be updated directly');
select throws_ok('select private.process_likes()', '42501', null, 'the like job cannot be run from the app');

-- ---------------------------------------------------------------------------
-- Liking and the veto window
-- ---------------------------------------------------------------------------
select lives_ok(
  format('select set_config(''test.like_ab'', public.like_duo(%L, %L)::text, true)', :duo_a, :duo_b),
  'a member can like a compatible duo'
);
:as_owner
select is(
  (select status::text || ' ' || (veto_deadline - created_at = interval '24 hours')::text
   from public.duo_likes where id = current_setting('test.like_ab')::uuid),
  'pending_veto true',
  'a new like waits 24 hours for the partner''s veto'
);
:as_ana
select throws_ok(format('select public.like_duo(%L, %L)', :duo_a, :duo_b), '22023', 'your duo already liked this duo',
  'a duo can like another duo only once');
select throws_ok(format('select public.like_duo(%L, %L)', :duo_a, :duo_a), '42501', 'duo not found',
  'a duo cannot like itself');
:as_cal
select throws_ok(format('select public.like_duo(%L, %L)', :duo_a, :duo_e), '42501', 'duo not found',
  'you cannot like for a duo you are not in');

:as_ben
select is((select count(*)::int from public.duo_likes), 1, 'the partner sees the like in the veto inbox');
:as_cal
select is((select count(*)::int from public.duo_likes), 0, 'the liked duo never sees the like');
:as_zed
select is((select count(*)::int from public.duo_likes), 0, 'a stranger sees no likes');

:as_ana
select throws_ok(format('select public.veto_like(%L)', current_setting('test.like_ab')), '42501',
  'only your friend can decide on this like', 'the person who liked cannot veto their own like');
:as_cal
select throws_ok(format('select public.veto_like(%L)', current_setting('test.like_ab')), '42501', 'like not found',
  'someone outside the duo cannot veto');
:as_ben
select lives_ok(format('select public.veto_like(%L)', current_setting('test.like_ab')), 'the partner can veto within 24 hours');
:as_owner
select is((select status::text from public.duo_likes where id = current_setting('test.like_ab')::uuid), 'vetoed',
  'a vetoed like is recorded');
:as_ana
select is((select count(*)::int from public.duo_likes), 0, 'vetoes are never shown, even inside the duo');
:as_owner
select private.process_likes(now() + interval '2 days');
select is((select status::text from public.duo_likes where id = current_setting('test.like_ab')::uuid), 'vetoed',
  'the like job never revives a vetoed like');

-- The window closes after 24 hours; the job then makes the like active.
:as_ana
select set_config('test.like_ae', public.like_duo(:duo_a, :duo_e)::text, true);
:as_owner
update public.duo_likes set created_at = now() - interval '25 hours', veto_deadline = now() - interval '1 hour'
where id = current_setting('test.like_ae')::uuid;
:as_ben
select throws_ok(format('select public.veto_like(%L)', current_setting('test.like_ae')), '22023', 'the veto window has closed',
  'the partner cannot veto after 24 hours');
:as_owner
select is(private.process_likes(now()), 0, 'a one-sided like makes no match');
select is((select status::text from public.duo_likes where id = current_setting('test.like_ae')::uuid), 'active',
  'after the window the like becomes active');

-- ---------------------------------------------------------------------------
-- Matching: the partner approves early and the other duo had already liked back.
-- ---------------------------------------------------------------------------
-- Ivy already has Orchid from earlier; she keeps her original unlock.
insert into public.unlocked_colors (user_id, color, unlocked_at) values (:ivy, 'orchid', '2020-01-01');

:as_ivy
select set_config('test.like_ea', public.like_duo(:duo_e, :duo_a)::text, true);
:as_jay
select lives_ok(
  format('select set_config(''test.match_ae'', coalesce(public.approve_like(%L)::text, ''''), true)', current_setting('test.like_ea')),
  'the partner can approve a like early'
);
select isnt(current_setting('test.match_ae'), '', 'approving a like the other duo already returned makes a match at once');
:as_owner
select is((select mix_color from public.matches where id = nullif(current_setting('test.match_ae'), '')::uuid), 'orchid',
  'a pink and lavender match chats in Orchid');
select set_eq(
  format('select user_id from public.unlocked_colors where source_match = %L', current_setting('test.match_ae')),
  format('values (%L::uuid), (%L::uuid), (%L::uuid)', :ana, :ben, :jay),
  'the mix unlocks for everyone in the match who didn''t have it'
);
select is((select unlocked_at from public.unlocked_colors where user_id = :ivy and color = 'orchid'), '2020-01-01'::timestamptz,
  'someone who already had the mix keeps their original unlock');

:as_ana
select is((select count(*)::int from public.matches), 1, 'a match member sees the match');
select is((select count(*)::int from public.profiles where id in (:ivy, :jay)), 2, 'a match member can read the other duo''s profiles');
select is((select count(*)::int from public.duos where id = :duo_e), 1, 'a match member can read the other duo');
:as_cal
select is((select count(*)::int from public.matches), 0, 'a stranger does not see the match');
select is((select count(*)::int from public.profiles where id in (:ivy, :jay)), 0, 'a stranger cannot read matched profiles');
:as_jay
select throws_ok(format('select public.approve_like(%L)', current_setting('test.like_ea')), '22023', 'the veto window has closed',
  'a like cannot be approved twice');

-- Same color on both sides, both windows close in the same job run: exactly one match, no unlock.
:as_ana
select public.like_duo(:duo_a, :duo_f);
:as_kim
select public.like_duo(:duo_f, :duo_a);
:as_owner
select is(private.process_likes(now() + interval '25 hours'), 1, 'two likes closing in the same run make exactly one match');
select is((select mix_color from public.matches where duo_low = least(:duo_a, :duo_f)::uuid and duo_high = greatest(:duo_a, :duo_f)::uuid),
  'pink', 'two pink duos chat in pink');
select is(
  (select count(*)::int from public.unlocked_colors u join public.matches m on m.id = u.source_match
   where m.duo_low = least(:duo_a, :duo_f)::uuid and m.duo_high = greatest(:duo_a, :duo_f)::uuid),
  0,
  'a same-color match unlocks nothing new'
);

-- Active likes with no reply expire after 30 days.
insert into public.duo_likes (from_duo, to_duo, liked_by, status, created_at, veto_deadline, decided_at)
values (:duo_b, :duo_e, :cal, 'active', now() - interval '32 days', now() - interval '31 days', now() - interval '31 days');
select private.process_likes(now());
select is((select status::text from public.duo_likes where from_duo = :duo_b and to_duo = :duo_e), 'expired',
  'an active like with no reply expires after 30 days');

-- 200 likes per duo per day.
select private.take_rate_limit(:duo_b, 'duo_likes', interval '1 day', 200, 200);
:as_cal
select throws_ok(format('select public.like_duo(%L, %L)', :duo_b, :duo_a), '54000', 'daily limit reached',
  'a duo can like at most 200 duos a day');

-- ---------------------------------------------------------------------------
-- Unmatch
-- ---------------------------------------------------------------------------
:as_zed
select throws_ok(format('select public.unmatch(%L)', current_setting('test.match_ae')), '42501', 'match not found',
  'a stranger cannot unmatch');
:as_jay
select lives_ok(format('select public.unmatch(%L)', current_setting('test.match_ae')), 'any of the four people can unmatch');
:as_ana
select is((select status from public.matches where id = current_setting('test.match_ae')::uuid), 'ended',
  'unmatching ends the match for everyone');
select is((select count(*)::int from public.unlocked_colors where user_id = :ana and color = 'orchid'), 1,
  'the mix stays unlocked after unmatching');
select is((select count(*)::int from public.profiles where id in (:ivy, :jay)), 0,
  'after unmatching the other duo''s profiles are hidden again');

-- ---------------------------------------------------------------------------
-- Blocks
-- ---------------------------------------------------------------------------
:as_lee
select throws_ok(format('select public.block_user(%L)', :lee), '22023', 'person not found', 'you cannot block yourself');
select lives_ok(format('select public.block_user(%L)', :ana), 'anyone can block a person');
select is((select status from public.matches where duo_low = least(:duo_a, :duo_f)::uuid and duo_high = greatest(:duo_a, :duo_f)::uuid),
  'ended', 'a block ends the match between their duos');
select is((select count(*)::int from public.blocks), 1, 'the blocker sees their block');
:as_ana
select is((select count(*)::int from public.blocks), 0, 'the blocked person cannot see who blocked them');
:as_owner
select ok(not private.duo_visible(:duo_a, :duo_f) and not private.duo_visible(:duo_f, :duo_a),
  'blocked people''s duos are hidden from each other');

-- Blocking your own duo partner dissolves that duo.
:as_ben
select public.block_user(:ana);
:as_owner
select is((select status::text from public.duos where id = :duo_a), 'dissolved', 'blocking your duo partner dissolves the duo');

select * from finish();
rollback;
