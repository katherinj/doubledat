begin;
create extension if not exists pgtap with schema extensions;

select plan(20);

-- ---------------------------------------------------------------------------
-- Fixtures: Ann has a profile with a location, Bo has a profile, Cy has signed in but has no profile yet.
-- ---------------------------------------------------------------------------
\set ann '''a1000000-0000-0000-0000-000000000001'''
\set bo '''a1000000-0000-0000-0000-000000000002'''
\set cy '''a1000000-0000-0000-0000-000000000003'''
\set as_ann 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"a1000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_cy 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"a1000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'

insert into auth.users (id, email) values
  (:ann, 'test-ann@example.test'),
  (:bo, 'test-bo@example.test'),
  (:cy, 'test-cy@example.test');

insert into public.profiles (id, first_name, pronouns, gender_identity, interested_in, age_min, age_max, bio) values
  (:ann, 'Ann', '{she/her}', '{woman}', '{man}', 24, 34, 'Mini golf champion'),
  (:bo, 'Bo', '{he/him}', '{man}', '{woman}', 22, 30, null);
insert into private.profile_sensitive (user_id, birthdate, location) values
  (:ann, (current_date - interval '27 years')::date, extensions.st_setsrid(extensions.st_makepoint(-97.743, 30.267), 4326)::extensions.geography),
  (:bo, (current_date - interval '25 years')::date, null);

-- ---------------------------------------------------------------------------
-- Lockdown
-- ---------------------------------------------------------------------------
select ok(
  not has_function_privilege('anon', 'public.update_profile(text, text[], text[], text[], int, int, text)', 'execute'),
  'anonymous users cannot call update_profile'
);

:as_cy
select throws_ok(
  $$ select public.update_profile('Cy') $$,
  '42501', 'complete your profile first',
  'someone without a profile cannot edit one'
);

-- ---------------------------------------------------------------------------
-- Editing
-- ---------------------------------------------------------------------------
:as_ann
select is(
  (select first_name from public.update_profile(
    p_first_name => '  Annie ',
    p_pronouns => '{she/they}',
    p_gender_identity => '{woman,nonbinary}',
    p_interested_in => '{man,nonbinary}',
    p_age_min => 25,
    p_age_max => 35,
    p_bio => '  Karaoke first, questions later  '
  )),
  'Annie',
  'a person can edit their profile, and the name is trimmed'
);
select is(
  (select row(pronouns, gender_identity, interested_in, age_min, age_max, bio)::text from public.profiles where id = :ann),
  row('{she/they}'::text[], '{woman,nonbinary}'::text[], '{man,nonbinary}'::text[], 25, 35, 'Karaoke first, questions later')::text,
  'every edited field is saved, and the bio is trimmed'
);

select public.update_profile(p_first_name => 'Annie', p_bio => '   ');
select ok((select bio is null from public.profiles where id = :ann), 'a blank bio clears it');

reset role;
select is(
  (select birthdate from private.profile_sensitive where user_id = :ann),
  (current_date - interval '27 years')::date,
  'editing never changes the birthdate'
);
select ok(
  (select location is not null from private.profile_sensitive where user_id = :ann),
  'editing never clears the location'
);
select is((select first_name from public.profiles where id = :bo), 'Bo', 'editing changes only my own profile');

-- ---------------------------------------------------------------------------
-- Guards
-- ---------------------------------------------------------------------------
:as_ann
select throws_ok(
  $$ select public.update_profile(repeat('a', 41)) $$,
  '22023', 'first name must be 1 to 40 characters',
  'a name over 40 characters is refused'
);
select throws_ok(
  $$ select public.update_profile('   ') $$,
  '22023', 'first name must be 1 to 40 characters',
  'a blank name is refused'
);
select throws_ok(
  $$ select public.update_profile('Ann', p_age_min => 30, p_age_max => 25) $$,
  '22023', 'age range must be within 18 to 99',
  'an upside-down age range is refused'
);
select throws_ok(
  $$ select public.update_profile('Ann', p_age_min => 17) $$,
  '22023', 'age range must be within 18 to 99',
  'an age range under 18 is refused'
);
select throws_ok(
  $$ select public.update_profile('Ann', p_bio => repeat('a', 301)) $$,
  '22023', 'bio must be 300 characters or fewer',
  'a bio over 300 characters is refused'
);
select throws_ok(
  $$ select public.update_profile('Ann', p_pronouns => array_fill('x'::text, array[11])) $$,
  '22023', 'each list allows up to 10 labels of 1 to 40 characters',
  'more than 10 labels are refused'
);
select is((select first_name from public.profiles where id = :ann), 'Annie', 'a refused edit changes nothing');

-- ---------------------------------------------------------------------------
-- complete_profile cannot change a stored birthdate
-- ---------------------------------------------------------------------------
select throws_ok(
  $$ select public.complete_profile(p_first_name => 'Ann', p_birthdate => (current_date - interval '30 years')::date) $$,
  '22023', 'birthdate cannot be changed',
  'calling complete_profile again with a different birthdate is refused'
);
select lives_ok(
  $$ select public.complete_profile(p_first_name => 'Ann', p_birthdate => (current_date - interval '27 years')::date) $$,
  'calling it again with the same birthdate still works'
);
reset role;
select is(
  (select birthdate from private.profile_sensitive where user_id = :ann),
  (current_date - interval '27 years')::date,
  'the stored birthdate is unchanged'
);

-- ---------------------------------------------------------------------------
-- Rate limit: 30 edits a day. Two were used above; refused edits fail before the limit is counted.
-- ---------------------------------------------------------------------------
:as_ann
select lives_ok(
  $$ select public.update_profile('Ann') from generate_series(1, 28) $$,
  'up to 30 edits a day are allowed'
);
select throws_ok(
  $$ select public.update_profile('Ann') $$,
  '54000', null,
  'the 31st edit in a day is refused'
);

select * from finish();
rollback;
