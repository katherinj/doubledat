begin;
create extension if not exists pgtap with schema extensions;

select plan(28);

-- ---------------------------------------------------------------------------
-- Fixtures: three fake users. Dates are relative to today so tests don't age.
-- ---------------------------------------------------------------------------
insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'test-kat@example.test'),
  ('22222222-2222-2222-2222-222222222222', 'test-maya@example.test'),
  ('33333333-3333-3333-3333-333333333333', 'test-young@example.test');

-- ---------------------------------------------------------------------------
-- Schema shape and lockdown
-- ---------------------------------------------------------------------------
select ok(
  (select relrowsecurity and relforcerowsecurity from pg_class where oid = 'public.profiles'::regclass),
  'row level security is enabled and forced on profiles'
);
select ok(
  (select relrowsecurity and relforcerowsecurity from pg_class where oid = 'private.profile_sensitive'::regclass),
  'row level security is enabled and forced on profile_sensitive'
);
select hasnt_column('public', 'profiles', 'birthdate', 'birthdate is not stored on the public profile');
select hasnt_column('public', 'profiles', 'orientation', 'orientation is not stored on the public profile');
select ok(not has_schema_privilege('authenticated', 'private', 'usage'), 'signed-in users cannot use the private schema');
select ok(not has_schema_privilege('anon', 'private', 'usage'), 'anonymous users cannot use the private schema');
select ok(
  not has_function_privilege('anon', 'public.complete_profile(text, date, text[], text[], text[], int, int, text, text, boolean, text[], double precision, double precision)', 'execute'),
  'anonymous users cannot call complete_profile'
);

-- ---------------------------------------------------------------------------
-- complete_profile happy path
-- ---------------------------------------------------------------------------
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
set local role authenticated;

select is(
  (select first_name from public.complete_profile(
    p_first_name => '  Kat ',
    p_birthdate => (current_date - interval '25 years')::date,
    p_pronouns => '{she/her}',
    p_gender_identity => '{woman}',
    p_interested_in => '{woman,non-binary}',
    p_age_min => 21,
    p_age_max => 32,
    p_bio => 'Tacos and trivia',
    p_city => 'Austin',
    p_orientation => '{queer}',
    p_latitude => 30.267153,
    p_longitude => -97.743057
  )),
  'Kat',
  'a signed-in adult can complete their profile, and the name is trimmed'
);

select is(
  (select background_color from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  'white',
  'a new profile starts with a white background'
);

select lives_ok(
  $$ select public.complete_profile(p_first_name => 'Katherine', p_birthdate => (current_date - interval '25 years')::date) $$,
  'calling complete_profile again edits the profile instead of failing'
);
select is(
  (select count(*)::int from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  1,
  'editing a profile does not create a second row'
);

-- ---------------------------------------------------------------------------
-- complete_profile guards
-- ---------------------------------------------------------------------------
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Kat', p_birthdate => (current_date - interval '18 years' + interval '1 day')::date) $$,
  '22023', 'you must be 18 or older',
  'someone one day short of 18 is rejected'
);
-- A new person, since a stored birthdate can't be changed (20261220000000_profile_edit.sql).
reset role;
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
set local role authenticated;
select lives_ok(
  $$ select public.complete_profile(p_first_name => 'Jo', p_birthdate => (current_date - interval '18 years')::date) $$,
  'someone turning 18 today is accepted'
);
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
set local role authenticated;
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Kat', p_birthdate => (current_date + 1)) $$,
  '22023', 'birthdate is invalid',
  'a birthdate in the future is rejected'
);
select throws_ok(
  $$ select public.complete_profile(p_first_name => '   ', p_birthdate => (current_date - interval '25 years')::date) $$,
  '22023', 'first name must be 1 to 40 characters',
  'a blank first name is rejected'
);
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Kat', p_birthdate => (current_date - interval '25 years')::date, p_age_min => 30, p_age_max => 25) $$,
  '22023', 'age range must be within 18 to 99',
  'an age range with max below min is rejected'
);
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Kat', p_birthdate => (current_date - interval '25 years')::date, p_age_min => 17) $$,
  '22023', 'age range must be within 18 to 99',
  'an age range that includes minors is rejected'
);
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Kat', p_birthdate => (current_date - interval '25 years')::date, p_pronouns => '{she/her,""}') $$,
  '22023', 'each list allows up to 10 labels of 1 to 40 characters',
  'an empty pronoun label is rejected'
);
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Kat', p_birthdate => (current_date - interval '25 years')::date, p_latitude => 30.2) $$,
  '22023', 'latitude and longitude must be given together',
  'a latitude without a longitude is rejected'
);
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Kat', p_birthdate => (current_date - interval '25 years')::date, p_latitude => 91, p_longitude => 0) $$,
  '22023', 'location is out of range',
  'an out-of-range latitude is rejected'
);

-- ---------------------------------------------------------------------------
-- No direct writes, no private reads
-- ---------------------------------------------------------------------------
select throws_ok(
  $$ update public.profiles set background_color = 'pink' where id = '11111111-1111-1111-1111-111111111111' $$,
  '42501', null,
  'a user cannot set their own background color directly'
);
select throws_ok(
  $$ insert into public.profiles (id, first_name) values ('22222222-2222-2222-2222-222222222222', 'Fake') $$,
  '42501', null,
  'a user cannot insert a profile directly, even for someone else'
);
select throws_ok(
  $$ select * from private.profile_sensitive $$,
  '42501', null,
  'a user cannot read the private sensitive data table'
);

-- ---------------------------------------------------------------------------
-- Visibility: strangers see nothing
-- ---------------------------------------------------------------------------
reset role;
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
set local role authenticated;
select public.complete_profile(p_first_name => 'Maya', p_birthdate => (current_date - interval '24 years')::date);

select is(
  (select count(*)::int from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  0,
  'a stranger cannot read another person''s profile'
);
select is(
  (select count(*)::int from public.profiles),
  1,
  'a user sees only their own profile'
);

-- ---------------------------------------------------------------------------
-- Not signed in
-- ---------------------------------------------------------------------------
reset role;
select set_config('request.jwt.claims', '', true);
set local role authenticated;
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Ghost', p_birthdate => (current_date - interval '25 years')::date) $$,
  '42501', 'not signed in',
  'complete_profile rejects a caller with no user id'
);

-- ---------------------------------------------------------------------------
-- Stored data (checked as the database owner)
-- ---------------------------------------------------------------------------
reset role;
select ok(
  (select location is null from private.profile_sensitive where user_id = '11111111-1111-1111-1111-111111111111'),
  'a later edit without a location clears the stored location'
);

-- Location rounding: set it again with precise coordinates and check what was stored.
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
set local role authenticated;
select public.complete_profile(
  p_first_name => 'Kat',
  p_birthdate => (current_date - interval '25 years')::date,
  p_latitude => 30.267153,
  p_longitude => -97.743057
);
reset role;
select is(
  (select array[extensions.st_y(location::extensions.geometry), extensions.st_x(location::extensions.geometry)]
   from private.profile_sensitive where user_id = '11111111-1111-1111-1111-111111111111'),
  array[30.267, -97.743]::double precision [],
  'location is stored rounded to about 100 meters'
);

select * from finish();
rollback;
