begin;
create extension if not exists pgtap with schema extensions;

select plan(31);

-- ---------------------------------------------------------------------------
-- Fixtures. Ages are fixed relative to today so tests never drift.
--   Duo A (pink):     Ana (woman, dates men, 21-30)   + Ben (man, dates women)
--   Duo B (blue):     Cal (man, dates women)           + Dee (woman, dates men)     -> works (Ana-Cal, Ben-Dee)
--   Duo C (mint):     Eve (woman, dates women)         + Fay (woman, dates women)   -> no pairing works
--   Duo D (peach):    Gus (man, 40, dates women)       + Hal (man, 40, dates women) -> outside Ana's age range
--   Duo E (lavender): Ivy (woman, dates men)           + Jay (man, dates women)     -> works only crossed (Ana-Jay, Ben-Ivy)
--   Duo G (mint):     Ana + Cal                        -> shares a person with A and B
-- ---------------------------------------------------------------------------
\set ana '''20000000-0000-0000-0000-000000000001'''
\set ben '''20000000-0000-0000-0000-000000000002'''
\set cal '''20000000-0000-0000-0000-000000000003'''
\set dee '''20000000-0000-0000-0000-000000000004'''
\set eve '''20000000-0000-0000-0000-000000000005'''
\set fay '''20000000-0000-0000-0000-000000000006'''
\set gus '''20000000-0000-0000-0000-000000000007'''
\set hal '''20000000-0000-0000-0000-000000000008'''
\set ivy '''20000000-0000-0000-0000-000000000009'''
\set jay '''20000000-0000-0000-0000-000000000010'''
\set duo_a '''d2000000-0000-0000-0000-00000000000a'''
\set duo_b '''d2000000-0000-0000-0000-00000000000b'''
\set duo_c '''d2000000-0000-0000-0000-00000000000c'''
\set duo_d '''d2000000-0000-0000-0000-00000000000d'''
\set duo_e '''d2000000-0000-0000-0000-00000000000e'''
\set duo_g '''d2000000-0000-0000-0000-000000000010'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"20000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"20000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_anon 'reset role; set local role anon;'
\set as_owner 'reset role;'

-- These tests count exact cards, so hide whatever the local seed added: paused duos never show in
-- Discover. Rolled back with everything else at the end.
update public.duos set status = 'paused' where status = 'active';

insert into auth.users (id, email)
select id, 'discover-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay, :gus, :hal, :ivy, :jay]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name, pronouns, gender_identity, interested_in, age_min, age_max, bio) values
  (:ana, 'Ana', '{she/her}', '{woman}', '{man}', 21, 30, 'Tacos'),
  (:ben, 'Ben', '{he/him}', '{man}', '{woman}', 18, 99, null),
  (:cal, 'Cal', '{he/him}', '{man}', '{woman}', 18, 99, null),
  (:dee, 'Dee', '{she/her}', '{woman}', '{man}', 18, 99, null),
  (:eve, 'Eve', '{she/her}', '{woman}', '{woman}', 18, 99, null),
  (:fay, 'Fay', '{she/her}', '{woman}', '{woman}', 18, 99, null),
  (:gus, 'Gus', '{he/him}', '{man}', '{woman}', 35, 45, null),
  (:hal, 'Hal', '{he/him}', '{man}', '{woman}', 18, 99, null),
  (:ivy, 'Ivy', '{she/her}', '{woman}', '{man}', 18, 99, null),
  (:jay, 'Jay', '{they/them}', '{man}', '{woman}', 18, 99, null);

-- Discover shows only duos whose people both have a photo.
insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved' from public.profiles
where not exists (select 1 from public.photos as ph where ph.user_id = profiles.id);

insert into private.profile_sensitive (user_id, birthdate, location)
select id, (current_date - interval '25 years')::date, null
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay, :ivy, :jay]::uuid[]) as id;
insert into private.profile_sensitive (user_id, birthdate)
select id, (current_date - interval '40 years')::date from unnest(array[:gus, :hal]::uuid[]) as id;
-- Ana and Cal have locations about 2.1 miles apart, and Jay is about 4.8 miles from Ana. Their partners have none.
update private.profile_sensitive set location = 'SRID=4326;POINT(-97.743 30.267)' where user_id = :ana;
update private.profile_sensitive set location = 'SRID=4326;POINT(-97.743 30.297)' where user_id = :cal;
update private.profile_sensitive set location = 'SRID=4326;POINT(-97.743 30.337)' where user_id = :jay;

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now() - interval '5 days'),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now() - interval '4 days'),
  (:duo_c, :eve, :fay, :eve, 'Duo C', 'mint', 'active', now() - interval '3 days'),
  (:duo_d, :gus, :hal, :gus, 'Duo D', 'peach', 'active', now() - interval '2 days'),
  (:duo_e, :ivy, :jay, :ivy, 'Duo E', 'lavender', 'active', now() - interval '1 day'),
  (:duo_g, :ana, :cal, :ana, 'Duo G', 'mint', 'active', now());

-- ---------------------------------------------------------------------------
-- Compatibility rules
-- ---------------------------------------------------------------------------
select ok(private.compatible(:ana, :cal), 'two people who date each other''s gender and age are compatible');
select ok(not private.compatible(:ana, :eve), 'people who don''t date each other''s gender are not compatible');
select ok(not private.compatible(:ana, :gus), 'someone outside the other''s age range is not compatible');
select ok(private.duos_compatible(:duo_a, :duo_b), 'duos work when the straight pairing works');
select ok(private.duos_compatible(:duo_a, :duo_e), 'duos work when only the crossed pairing works');
select ok(not private.duos_compatible(:duo_a, :duo_c), 'duos with no working pairing are not compatible');
select ok(not private.duos_compatible(:duo_a, :duo_d), 'duos outside each other''s age ranges are not compatible');

update public.duos set group_hang_ok = true where id = :duo_a;
select ok(not private.duos_compatible(:duo_a, :duo_c), 'a group hang needs both duos to opt in');
update public.duos set group_hang_ok = true where id = :duo_c;
select ok(private.duos_compatible(:duo_a, :duo_c), 'duos that both allow group hangs skip the dating check');
update public.duos set group_hang_ok = false where id in (:duo_a, :duo_c);

-- ---------------------------------------------------------------------------
-- discover_duos
-- ---------------------------------------------------------------------------
:as_ana
select set_eq(
  format('select duo_id from public.discover_duos(%L)', :duo_a),
  format('values (%L::uuid), (%L::uuid)', :duo_b, :duo_e),
  'discover shows only compatible duos that share no one with yours'
);
select is(
  (select distance_miles from public.discover_duos(:duo_a) where duo_id = :duo_b),
  2,
  'distance is rounded to whole miles'
);
select is(
  (select distance_miles from public.discover_duos(:duo_a) where duo_id = :duo_e),
  5,
  'a duo shows when only one of its people has a location'
);
select is(
  (select duo_id from public.discover_duos(:duo_a, 1)),
  :duo_b::uuid,
  'closer duos come first and the limit is respected'
);
select is(
  (select jsonb_agg(m->>'first_name' order by m->>'first_name') from public.discover_duos(:duo_a), jsonb_array_elements(members) as m
   where duo_id = :duo_e),
  '["Ivy", "Jay"]'::jsonb,
  'cards carry both members'
);
select is(
  (select (m->>'age')::int from public.discover_duos(:duo_a), jsonb_array_elements(members) as m where m->>'first_name' = 'Ivy'),
  25,
  'cards show age, not birthdate'
);
select is(
  (select count(*)::int from public.discover_duos(:duo_a), jsonb_array_elements(members) as m
   where m ?| array['gender_identity', 'interested_in', 'orientation', 'birthdate', 'location']),
  0,
  'cards never include gender, who someone dates, orientation, birthdate or location'
);

select throws_ok(format('select * from public.discover_duos(%L, 0)', :duo_a), '22023', 'limit must be between 1 and 50',
  'a limit below 1 is refused');
select throws_ok(format('select * from public.discover_duos(%L, 51)', :duo_a), '22023', 'limit must be between 1 and 50',
  'a limit above 50 is refused');
select throws_ok(format('select * from public.discover_duos(%L)', :duo_b), '42501', 'duo not found',
  'you cannot browse as a duo you are not in');

:as_anon
select throws_ok(format('select * from public.discover_duos(%L)', :duo_a), '42501', null,
  'signed-out callers cannot browse');

-- Paused duos are hidden, and browsing as a paused duo is refused.
:as_owner
update public.duos set status = 'paused' where id = :duo_e;
:as_ana
select set_eq(format('select duo_id from public.discover_duos(%L)', :duo_a), format('values (%L::uuid)', :duo_b),
  'paused duos are hidden');
:as_owner
update public.duos set status = 'active' where id = :duo_e;
update public.duos set status = 'paused' where id = :duo_a;
:as_ana
select throws_ok(format('select * from public.discover_duos(%L)', :duo_a), '22023', 'this duo isn''t active',
  'a paused duo cannot browse');
:as_owner
update public.duos set status = 'active' where id = :duo_a;

-- A deleted account hides its duos.
update public.profiles set deleted_at = now() where id = :jay;
:as_ana
select set_eq(format('select duo_id from public.discover_duos(%L)', :duo_a), format('values (%L::uuid)', :duo_b),
  'duos with a deleted member are hidden');
:as_owner
update public.profiles set deleted_at = null where id = :jay;

-- ---------------------------------------------------------------------------
-- Passes
-- ---------------------------------------------------------------------------
:as_ana
select lives_ok(format('select public.pass_duo(%L, %L)', :duo_a, :duo_b), 'a member can pass on a duo');
select set_eq(format('select duo_id from public.discover_duos(%L)', :duo_a), format('values (%L::uuid)', :duo_e),
  'a passed duo is hidden');
select throws_ok('select * from public.passes', '42501', null, 'passes are never readable, even by the duo that passed');
:as_owner
update public.passes set created_at = now() - interval '91 days' where from_duo = :duo_a;
:as_ana
select is((select count(*)::int from public.discover_duos(:duo_a) where duo_id = :duo_b), 1,
  'a pass expires after 90 days');
:as_cal
select throws_ok(format('select public.pass_duo(%L, %L)', :duo_a, :duo_e), '42501', 'duo not found',
  'you cannot pass for a duo you are not in');

-- ---------------------------------------------------------------------------
-- Daily card limit (300 per person)
-- ---------------------------------------------------------------------------
:as_owner
delete from private.rate_limits;
:as_ana
select is((select count(*)::int from public.discover_duos(:duo_a)), 2, 'discover returns cards');
:as_owner
select is(private.rate_limit_remaining(:ana, 'discover_cards', interval '1 day', 300), 298,
  'only the cards actually returned count toward the daily limit');
select private.take_rate_limit(:ana, 'discover_cards', interval '1 day', 300, 298);
:as_ana
select throws_ok(format('select * from public.discover_duos(%L)', :duo_a), '54000', 'daily limit reached',
  'after 300 cards in a day discover stops');

select * from finish();
rollback;
