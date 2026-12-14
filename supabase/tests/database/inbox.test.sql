begin;
create extension if not exists pgtap with schema extensions;

select plan(16);

-- ---------------------------------------------------------------------------
-- Fixtures (all 25 years old).
--   Duo A (pink): Ana (woman, dates men) + Ben (man, dates women)
--   Duo B (blue): Cal (man, dates women) + Dee (woman, dates men)
--   Duo E (lavender): Ivy (woman, dates men) + Jay (man, dates women)
--   Zed: has a profile, no duo.
-- ---------------------------------------------------------------------------
\set ana '''40000000-0000-0000-0000-000000000001'''
\set ben '''40000000-0000-0000-0000-000000000002'''
\set cal '''40000000-0000-0000-0000-000000000003'''
\set dee '''40000000-0000-0000-0000-000000000004'''
\set ivy '''40000000-0000-0000-0000-000000000005'''
\set jay '''40000000-0000-0000-0000-000000000006'''
\set zed '''40000000-0000-0000-0000-000000000009'''
\set duo_a '''d4000000-0000-0000-0000-00000000000a'''
\set duo_b '''d4000000-0000-0000-0000-00000000000b'''
\set duo_e '''d4000000-0000-0000-0000-00000000000e'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"40000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"40000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"40000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"40000000-0000-0000-0000-000000000009"}'', true); set local role authenticated;'
\set as_anon 'reset role; select set_config(''request.jwt.claims'', null, true); set local role anon;'
\set as_owner 'reset role;'

insert into auth.users (id, email)
select id, 'inbox-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :ivy, :jay, :zed]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name, pronouns, gender_identity, interested_in) values
  (:ana, 'Ana', '{she/her}', '{woman}', '{man}'), (:ben, 'Ben', '{he/him}', '{man}', '{woman}'),
  (:cal, 'Cal', '{he/him}', '{man}', '{woman}'), (:dee, 'Dee', '{she/her}', '{woman}', '{man}'),
  (:ivy, 'Ivy', '{she/her}', '{woman}', '{man}'), (:jay, 'Jay', '{he/him}', '{man}', '{woman}'),
  (:zed, 'Zed', '{he/him}', '{man}', '{woman}');

-- Discover shows only duos whose people both have an approved photo.
insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved' from public.profiles
where not exists (select 1 from public.photos as ph where ph.user_id = profiles.id);

insert into private.profile_sensitive (user_id, birthdate)
select id, (current_date - interval '25 years')::date
from unnest(array[:ana, :ben, :cal, :dee, :ivy, :jay, :zed]::uuid[]) as id;

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now()),
  (:duo_e, :ivy, :jay, :ivy, 'Duo E', 'lavender', 'active', now());

-- Ana likes Duo B and Duo E for Duo A.
:as_ana
select set_config('test.like_ab', public.like_duo(:duo_a, :duo_b)::text, true);
select set_config('test.like_ae', public.like_duo(:duo_a, :duo_e)::text, true);

-- ---------------------------------------------------------------------------
-- Who sees what
-- ---------------------------------------------------------------------------
:as_anon
select throws_ok('select * from public.my_likes()', '42501', null, 'signed-out callers cannot read likes');

:as_zed
select is((select count(*)::int from public.my_likes()), 0, 'a stranger sees no likes');

:as_cal
select is((select count(*)::int from public.my_likes()), 0, 'the liked duo never sees the likes');

:as_ana
select is((select count(*)::int from public.my_likes()), 2, 'the person who liked sees their likes');

:as_ben
select is((select count(*)::int from public.my_likes()), 2, 'the partner sees the likes waiting for a veto');
select is(
  (select liked_by::text || ' ' || status::text || ' ' || to_duo_name || ' ' || to_duo_color
   from public.my_likes() where like_id = current_setting('test.like_ab')::uuid),
  '40000000-0000-0000-0000-000000000001 pending_veto Duo B blue',
  'a like shows who liked, its status and the liked duo''s name and color'
);
select is(
  (select to_duo_members from public.my_likes() where like_id = current_setting('test.like_ab')::uuid),
  '[{"age": 25, "pronouns": ["he/him"], "first_name": "Cal"}, {"age": 25, "pronouns": ["she/her"], "first_name": "Dee"}]'::jsonb,
  'members show only first name, age and pronouns'
);
select is(
  (select count(*)::int from public.my_likes() as l, jsonb_array_elements(l.to_duo_members) as m
   where m ?| array['id', 'gender_identity', 'interested_in', 'birthdate', 'location', 'city', 'bio']),
  0,
  'no ids, gender, orientation, birthdate or location are returned'
);

-- ---------------------------------------------------------------------------
-- Likes leave the inbox when they stop waiting
-- ---------------------------------------------------------------------------
select lives_ok(format('select public.veto_like(%L)', current_setting('test.like_ae')), 'the partner vetoes one like');
select is((select count(*)::int from public.my_likes()), 1, 'a vetoed like disappears from the inbox');
:as_ana
select is((select count(*)::int from public.my_likes()), 1, 'the vetoed like is hidden from the person who liked too');

:as_ben
select lives_ok(format('select public.approve_like(%L)', current_setting('test.like_ab')), 'the partner says I''m in');
select is((select status::text from public.my_likes()), 'active', 'an approved like waits for the other duo to like back');

-- Duo B likes back; once Dee approves, the two duos match and the like leaves the inbox.
:as_cal
select set_config('test.like_ba', public.like_duo(:duo_b, :duo_a)::text, true);
reset role;
select set_config('request.jwt.claims', '{"sub":"40000000-0000-0000-0000-000000000004"}', true);
set local role authenticated;
select isnt(public.approve_like(current_setting('test.like_ba')::uuid), null, 'the like back makes a match');
:as_ana
select is((select count(*)::int from public.my_likes()), 0, 'likes between matched duos leave the inbox');

-- A block hides a waiting like.
:as_owner
delete from public.matches;
:as_ben
select public.block_user(:cal);
:as_ana
select is((select count(*)::int from public.my_likes()), 0, 'likes toward a blocked duo are hidden');

select * from finish();
rollback;
