begin;
create extension if not exists pgtap with schema extensions;

select plan(37);

-- ---------------------------------------------------------------------------
-- Fixtures.
--   Duo A: Ana (woman, dates men) + Ben (man, dates women)
--   Duo B: Cal (man, dates women) + Dee (woman, dates men)    -> A and B see each other in Discover
--   Duo C: Eve (woman, dates women) + Fay (woman, dates women) -> sees neither
--   Zed has a profile and no duo.
--   Ben, Cal and Dee already have a photo; Ana uploads hers during the tests.
-- ---------------------------------------------------------------------------
\set ana '''80000000-0000-0000-0000-000000000001'''
\set ben '''80000000-0000-0000-0000-000000000002'''
\set cal '''80000000-0000-0000-0000-000000000003'''
\set dee '''80000000-0000-0000-0000-000000000004'''
\set eve '''80000000-0000-0000-0000-000000000005'''
\set fay '''80000000-0000-0000-0000-000000000006'''
\set zed '''80000000-0000-0000-0000-000000000009'''
\set duo_a '''d8000000-0000-0000-0000-00000000000a'''
\set duo_b '''d8000000-0000-0000-0000-00000000000b'''
\set duo_c '''d8000000-0000-0000-0000-00000000000c'''
\set p1 '''80000000-0000-0000-0000-000000000001/00000000-0000-0000-0000-0000000000a1.jpg'''
\set p2 '''80000000-0000-0000-0000-000000000001/00000000-0000-0000-0000-0000000000a2.jpg'''
\set p3 '''80000000-0000-0000-0000-000000000001/00000000-0000-0000-0000-0000000000a3.jpg'''
\set p4 '''80000000-0000-0000-0000-000000000001/00000000-0000-0000-0000-0000000000a4.jpg'''
\set cal_folder '''80000000-0000-0000-0000-000000000003/00000000-0000-0000-0000-0000000000c1.jpg'''

\set as_ana 'reset role; select set_config(''request.jwt.claims'', json_build_object(''sub'', ''80000000-0000-0000-0000-000000000001'', ''amr'', json_build_array(json_build_object(''method'', ''otp'', ''timestamp'', extract(epoch from now())::bigint)))::text, true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"80000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"80000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_eve 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"80000000-0000-0000-0000-000000000005"}'', true); set local role authenticated;'
\set as_zed 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"80000000-0000-0000-0000-000000000009"}'', true); set local role authenticated;'
\set as_owner 'reset role;'

-- Keep the local seed's duos out of Discover so these tests see only their own.
update public.duos set status = 'paused' where status = 'active';

insert into auth.users (id, email)
select id, 'photos-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay, :zed]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name, gender_identity, interested_in) values
  (:ana, 'Ana', '{woman}', '{man}'), (:ben, 'Ben', '{man}', '{woman}'),
  (:cal, 'Cal', '{man}', '{woman}'), (:dee, 'Dee', '{woman}', '{man}'),
  (:eve, 'Eve', '{woman}', '{woman}'), (:fay, 'Fay', '{woman}', '{woman}'), (:zed, 'Zed', '{man}', '{woman}');

-- Everyone is in the same place, since Discover needs a location.
insert into private.profile_sensitive (user_id, birthdate, location)
select id, (current_date - interval '25 years')::date, 'SRID=4326;POINT(-97.743 30.267)'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay, :zed]::uuid[]) as id;

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now()),
  (:duo_c, :eve, :fay, :eve, 'Duo C', 'mint', 'active', now());

insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved'
from unnest(array[:ben, :cal, :dee, :eve, :fay]::uuid[]) as id;

-- ---------------------------------------------------------------------------
-- Locks
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'public.photos'::regclass),
  'photos has row level security enabled and forced');
select ok(not has_table_privilege('authenticated', 'public.photos', 'insert,update,delete'),
  'signed-in people cannot write photo rows directly');
select ok(not has_function_privilege('anon', 'public.add_photo(text)', 'execute'), 'signed-out callers cannot add photos');
select ok(not has_function_privilege('authenticated', 'private.review_photo(uuid, boolean)', 'execute'),
  'nobody signed in can approve a photo');
select results_eq(
  $$select public, file_size_limit, allowed_mime_types from storage.buckets where id = 'photos'$$,
  $$values (false, 5242880::bigint, array['image/jpeg', 'image/webp'])$$,
  'the photos bucket is private, 5 MB at most, JPEG or WebP only'
);

-- ---------------------------------------------------------------------------
-- Uploading and adding
-- ---------------------------------------------------------------------------
:as_cal
select is((select count(*)::int from public.discover_duos(:duo_b) where duo_id = :duo_a), 0,
  'a duo is left out of Discover while one of its people has no photo');

:as_ana
select lives_ok(
  format($$insert into storage.objects (bucket_id, name) values ('photos', %L), ('photos', %L), ('photos', %L), ('photos', %L)$$,
    :p1, :p2, :p3, :p4),
  'a person can upload into their own folder'
);
select throws_ok(format($$insert into storage.objects (bucket_id, name) values ('photos', %L)$$, :cal_folder), '42501', null,
  'a person cannot upload into someone else''s folder');

select lives_ok(format('select public.add_photo(%L)', :p1), 'an uploaded file can be added as a photo');
select results_eq(
  format('select position, status::text from public.photos where path = %L', :p1),
  $$values (1, 'pending')$$,
  'a new photo takes the first slot, not yet reviewed'
);
select throws_ok(
  format('select public.add_photo(%L)', '80000000-0000-0000-0000-000000000001/00000000-0000-0000-0000-0000000000ff.jpg'),
  '22023', 'photo not uploaded', 'a file that was never uploaded cannot be added');
select throws_ok(format('select public.add_photo(%L)', :cal_folder), '22023', 'invalid photo',
  'a file in someone else''s folder cannot be added');
select throws_ok(format('select public.add_photo(%L)', :p1), '22023', 'photo already added', 'a file cannot be added twice');
select lives_ok(format('select public.add_photo(%L), public.add_photo(%L)', :p2, :p3), 'a second and third photo fit');
reset role;
insert into public.photos (user_id, path, position)
select :ana, :ana || '/' || gen_random_uuid()::text || '.jpg', slot from generate_series(4, 6) as slot;
:as_ana
select throws_ok(format('select public.add_photo(%L)', :p4), '23514', 'too many photos', 'a seventh photo is refused');
reset role;
delete from public.photos where user_id = :ana and position > 3;
:as_ana
select is((select count(*)::int from public.photos where user_id = :ana), 3, 'a person sees their own photos');

-- ---------------------------------------------------------------------------
-- Who can see a photo
-- ---------------------------------------------------------------------------
:as_ben
select is((select count(*)::int from public.photos where user_id = :ana), 3,
  'a duo partner sees photos as soon as they are uploaded, without review');

:as_cal
select is((select count(*)::int from public.photos where user_id = :ana), 3,
  'so does someone whose duo can see hers in Discover');
select is((select count(*)::int from storage.objects where name = :p2), 1, 'they can read an unreviewed file');
select is(
  (select members from public.discover_duos(:duo_b) where duo_id = :duo_a) @> jsonb_build_array(jsonb_build_object('photo', :p1)),
  true,
  'once both people have a photo the duo shows in Discover, with her main photo'
);

:as_owner
select private.review_photo(id, false) from public.photos where path = :p1;

:as_cal
select is((select count(*)::int from public.photos where user_id = :ana), 2, 'a rejected photo is hidden from others');
select is((select count(*)::int from storage.objects where name = :p1), 0, 'and its file cannot be read');
select is(
  (select members from public.discover_duos(:duo_b) where duo_id = :duo_a) @> jsonb_build_array(jsonb_build_object('photo', :p2)),
  true,
  'Discover shows her next photo instead'
);

:as_owner
select private.review_photo(id, false) from public.photos where path in (:p2, :p3);

:as_cal
select is((select count(*)::int from public.discover_duos(:duo_b) where duo_id = :duo_a), 0,
  'a duo is left out of Discover when all of one person''s photos are rejected');

:as_owner
select private.review_photo(id, true) from public.photos where path = :p1;

:as_cal
select is((select count(*)::int from public.discover_duos(:duo_b) where duo_id = :duo_a), 1,
  'an approved photo brings the duo back');

:as_eve
select is((select count(*)::int from public.photos where user_id = :ana), 0, 'a duo that cannot see hers sees no photo');
select is((select count(*)::int from storage.objects where name = :p1), 0, 'and cannot read the file');

:as_zed
select is((select count(*)::int from public.photos where user_id = :ana), 0, 'a stranger sees no photo');

-- ---------------------------------------------------------------------------
-- Reordering and removing
-- ---------------------------------------------------------------------------
:as_ana
select lives_ok(
  format('select public.reorder_photos(array[(select id from public.photos where path = %L), (select id from public.photos where path = %L), (select id from public.photos where path = %L)])',
    :p3, :p1, :p2),
  'a person can reorder their photos'
);
select results_eq(
  'select path from public.photos where user_id = ''80000000-0000-0000-0000-000000000001'' order by position',
  format('values (%L), (%L), (%L)', :p3, :p1, :p2),
  'the new order is kept'
);
select throws_ok(
  format('select public.reorder_photos(array[(select id from public.photos where path = %L)])', :p3),
  '22023', 'invalid photo order', 'an order that leaves a photo out is refused');
select throws_ok(
  format('select public.reorder_photos(array[(select id from public.photos where path = %L), (select id from public.photos where path = %L), (select id from public.photos where user_id = %L)])',
    :p3, :p1, :ben),
  '22023', 'invalid photo order', 'an order with someone else''s photo is refused');

:as_ben
select throws_ok(
  format('select public.remove_photo((select id from public.photos where path = %L))', :p1),
  '42501', 'photo not found', 'a person cannot remove someone else''s photo');

:as_ana
select is(public.remove_photo((select id from public.photos where path = :p3)), :p3,
  'removing a photo returns its file path, for the app to delete the file');
select results_eq(
  'select path, position from public.photos where user_id = ''80000000-0000-0000-0000-000000000001'' order by position',
  format('values (%L, 1), (%L, 2)', :p1, :p2),
  'the remaining photos close up'
);

-- ---------------------------------------------------------------------------
-- Account deletion
-- ---------------------------------------------------------------------------
select lives_ok('select public.request_account_deletion()', 'a person deletes their account');

:as_cal
select is((select count(*)::int from storage.objects where name = :p1), 0,
  'their approved photo can no longer be read by anyone');

select * from finish();
rollback;
