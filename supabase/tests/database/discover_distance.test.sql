begin;
create extension if not exists pgtap with schema extensions;

select plan(44);

-- ---------------------------------------------------------------------------
-- Fixtures. Everyone can match everyone by gender and age, so only distance decides. Places are due north of Ana
-- (one degree of latitude is about 69 miles).
--   Duo A: Ana (no location yet) + Ben (no location)
--   Duo B: Cal, about 2 miles away + Dee, about 69 miles away  -> as near as Cal
--   Duo C: Eve and Fay, about 14 miles away
--   Duo D: Gus and Hal, about 69 miles away
--   Duo E: Ivy and Jay, no location
--   Duo F: Kim, about 2.2 miles away, + Lee, no location       -> rounds to 2 miles like duo B, but newer
--   Zed has signed in but has no profile.
-- ---------------------------------------------------------------------------
\set ana '''b3000000-0000-0000-0000-000000000001'''
\set ben '''b3000000-0000-0000-0000-000000000002'''
\set cal '''b3000000-0000-0000-0000-000000000003'''
\set dee '''b3000000-0000-0000-0000-000000000004'''
\set eve '''b3000000-0000-0000-0000-000000000005'''
\set fay '''b3000000-0000-0000-0000-000000000006'''
\set gus '''b3000000-0000-0000-0000-000000000007'''
\set hal '''b3000000-0000-0000-0000-000000000008'''
\set ivy '''b3000000-0000-0000-0000-000000000009'''
\set jay '''b3000000-0000-0000-0000-000000000010'''
\set kim '''b3000000-0000-0000-0000-000000000011'''
\set lee '''b3000000-0000-0000-0000-000000000012'''
\set zed '''b3000000-0000-0000-0000-000000000099'''
\set duo_a '''db300000-0000-0000-0000-00000000000a'''
\set duo_b '''db300000-0000-0000-0000-00000000000b'''
\set duo_c '''db300000-0000-0000-0000-00000000000c'''
\set duo_d '''db300000-0000-0000-0000-00000000000d'''
\set duo_e '''db300000-0000-0000-0000-00000000000e'''
\set duo_f '''db300000-0000-0000-0000-00000000000f'''
\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"b3000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"b3000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"b3000000-0000-0000-0000-000000000099"}'', true); set local role authenticated;'
\set as_owner 'reset role;'

-- Keep the local seed's duos out of Discover.
update public.duos set status = 'paused' where status = 'active';

insert into auth.users (id, email)
select id, 'distance-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay, :gus, :hal, :ivy, :jay, :kim, :lee, :zed]::uuid[])
  with ordinality as t(id, n);
insert into public.profiles (id, first_name, gender_identity, interested_in)
select id, 'Person', '{woman}', '{woman}'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay, :gus, :hal, :ivy, :jay, :kim, :lee]::uuid[]) as id;
insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay, :gus, :hal, :ivy, :jay, :kim, :lee]::uuid[]) as id;

insert into private.profile_sensitive (user_id, birthdate, location)
select id, (current_date - interval '25 years')::date, place::extensions.geography
from (values
  (:ana::uuid, null), (:ben, null),
  (:cal, 'SRID=4326;POINT(-97.743 30.296)'), (:dee, 'SRID=4326;POINT(-97.743 31.267)'),
  (:eve, 'SRID=4326;POINT(-97.743 30.467)'), (:fay, 'SRID=4326;POINT(-97.743 30.467)'),
  (:gus, 'SRID=4326;POINT(-97.743 31.267)'), (:hal, 'SRID=4326;POINT(-97.743 31.267)'),
  (:ivy, null), (:jay, null),
  (:kim, 'SRID=4326;POINT(-97.743 30.299)'), (:lee, null)
) as t(id, place);

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now() - interval '9 days'),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now() - interval '8 days'),
  (:duo_c, :eve, :fay, :eve, 'Duo C', 'mint', 'active', now() - interval '7 days'),
  (:duo_d, :gus, :hal, :gus, 'Duo D', 'peach', 'active', now() - interval '6 days'),
  (:duo_e, :ivy, :jay, :ivy, 'Duo E', 'lavender', 'active', now() - interval '5 days'),
  (:duo_f, :kim, :lee, :kim, 'Duo F', 'butter', 'active', now() - interval '4 days');

-- ---------------------------------------------------------------------------
-- Lockdown
-- ---------------------------------------------------------------------------
select ok(not has_function_privilege('anon', f, 'execute'), 'signed-out callers cannot call ' || f)
from unnest(array['public.update_location(double precision, double precision)', 'public.clear_location()',
  'public.set_max_distance(int)', 'public.my_discovery_settings()']) as f;
select ok(has_function_privilege('authenticated', f, 'execute'), 'signed-in callers can call ' || f)
from unnest(array['public.update_location(double precision, double precision)', 'public.clear_location()',
  'public.set_max_distance(int)', 'public.my_discovery_settings()']) as f;
select hasnt_column('public', 'profiles', 'max_distance_miles', 'the distance setting isn''t on the public profile');

:as_zed
select throws_ok('select public.update_location(30.267, -97.743)', '42501', 'complete your profile first',
  'update_location needs a profile');
select throws_ok('select public.clear_location()', '42501', 'complete your profile first',
  'clear_location needs a profile');
select throws_ok('select public.set_max_distance(10)', '42501', 'complete your profile first',
  'set_max_distance needs a profile');
select throws_ok('select * from public.my_discovery_settings()', '42501', 'complete your profile first',
  'my_discovery_settings needs a profile');

-- ---------------------------------------------------------------------------
-- Before sharing a location
-- ---------------------------------------------------------------------------
:as_ana
select throws_ok('select location from private.profile_sensitive', '42501', null, 'locations cannot be read directly');
select results_eq('select has_location, max_distance_miles from public.my_discovery_settings()', 'values (false, 25)',
  'the settings start with no location and 25 miles');
select throws_ok(format('select * from public.discover_duos(%L)', :duo_a), '22023', 'location needed',
  'Discover needs a location');

-- ---------------------------------------------------------------------------
-- Saving a location
-- ---------------------------------------------------------------------------
select throws_ok('select public.update_location(30.267, null)', '22023', 'latitude and longitude must be given together',
  'a latitude alone is refused');
select throws_ok('select public.update_location(91, 0)', '22023', 'location is out of range',
  'an impossible latitude is refused');
select throws_ok('select public.update_location(0, -181)', '22023', 'location is out of range',
  'an impossible longitude is refused');
select throws_ok($$select public.update_location('NaN', 0)$$, '22023', 'location is out of range',
  'a location that isn''t a number is refused');

select is(public.update_location(30.267153, -97.743057), true, 'a first location is saved');
select results_eq('select has_location, max_distance_miles from public.my_discovery_settings()', 'values (true, 25)',
  'the settings say there is a location, without the coordinates');
:as_owner
select is(
  (select extensions.st_astext(location) from private.profile_sensitive where user_id = :ana),
  'POINT(-97.743 30.267)', 'the location is stored rounded to about 100 meters');
select ok((select location is null from private.profile_sensitive where user_id = :ben),
  'nobody else''s location changes');

-- At most every 15 minutes
:as_ana
select is(public.update_location(40.7, -74.0), false, 'a second location within 15 minutes is ignored');
:as_owner
select is(
  (select extensions.st_astext(location) from private.profile_sensitive where user_id = :ana),
  'POINT(-97.743 30.267)', 'and the first one stays');
update private.profile_sensitive set location_updated_at = now() - interval '14 minutes 59 seconds' where user_id = :ana;
:as_ana
select is(public.update_location(40.7, -74.0), false, 'one just under 15 minutes later is still ignored');
:as_owner
update private.profile_sensitive set location_updated_at = now() - interval '15 minutes' where user_id = :ana;
:as_ana
select is(public.update_location(30.267, -97.743), true, 'one 15 minutes later is saved');

-- ---------------------------------------------------------------------------
-- Discover keeps to the distance
-- ---------------------------------------------------------------------------
select results_eq(
  format('select duo_id, distance_miles from public.discover_duos(%L)', :duo_a),
  format('values (%L::uuid, 2), (%L::uuid, 2), (%L::uuid, 14)', :duo_f, :duo_b, :duo_c),
  'within 25 miles: nearest first in whole miles, newest first when tied, and no duo without a location'
);
select lives_ok('select public.set_max_distance(5)', 'the distance can be changed');
select results_eq('select has_location, max_distance_miles from public.my_discovery_settings()', 'values (true, 5)', 'and the settings show it');
select set_eq(format('select duo_id from public.discover_duos(%L)', :duo_a),
  format('values (%L::uuid), (%L::uuid)', :duo_b, :duo_f), 'a shorter distance hides duos farther away');
select lives_ok('select public.set_max_distance(100)', 'the longest distance works');
select set_eq(format('select duo_id from public.discover_duos(%L)', :duo_a),
  format('values (%L::uuid), (%L::uuid), (%L::uuid), (%L::uuid)', :duo_b, :duo_c, :duo_d, :duo_f),
  'a longer distance shows duos farther away');
select throws_ok('select public.set_max_distance(7)', '22023', 'distance must be 5, 10, 25, 50 or 100 miles',
  'other distances are refused');
select throws_ok('select public.set_max_distance(null)', '22023', 'distance must be 5, 10, 25, 50 or 100 miles',
  'no distance is refused');

-- The setting and location are each person's own, even within a duo.
:as_ben
select results_eq('select has_location, max_distance_miles from public.my_discovery_settings()', 'values (false, 25)',
  'a duo partner has their own settings');
select throws_ok(format('select * from public.discover_duos(%L)', :duo_a), '22023', 'location needed',
  'and needs their own location');

-- Distance limits what Discover shows, not who can like whom.
:as_ana
select lives_ok('select public.set_max_distance(5)', 'back to a short distance');
select lives_ok(format('select public.like_duo(%L, %L)', :duo_a, :duo_c), 'a card already on screen can still be liked');

-- ---------------------------------------------------------------------------
-- Taking the location back
-- ---------------------------------------------------------------------------
select ok((public.export_my_data() -> 'sensitive') @> '{"max_distance_miles": 5, "location": {"latitude": 30.267}}',
  'a data export has the location and distance');
select lives_ok('select public.clear_location()', 'a person can delete their location');
:as_owner
select ok((select location is null from private.profile_sensitive where user_id = :ana), 'and it is gone');
:as_ana
select is(public.update_location(40.7, -74.0), false, 'deleting it doesn''t get around the 15 minutes');

select * from finish();
rollback;
