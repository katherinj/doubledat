begin;
create extension if not exists pgtap with schema extensions;

select plan(54);

-- ---------------------------------------------------------------------------
-- Fixtures: Ada signs up during the test. Bea is her duo partner, Cam and Dot are the other duo in a match with
-- them, Eli is a stranger. Fin is under 18.
-- ---------------------------------------------------------------------------
\set ada '''c4000000-0000-0000-0000-000000000001'''
\set bea '''c4000000-0000-0000-0000-000000000002'''
\set cam '''c4000000-0000-0000-0000-000000000003'''
\set dot '''c4000000-0000-0000-0000-000000000004'''
\set eli '''c4000000-0000-0000-0000-000000000005'''
\set fin '''c4000000-0000-0000-0000-000000000006'''
\set duo_ab '''dc400000-0000-0000-0000-00000000000a'''
\set duo_cd '''dc400000-0000-0000-0000-00000000000b'''
\set as_ada 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c4000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_bea 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c4000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cam 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c4000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_eli 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c4000000-0000-0000-0000-000000000005"}'', true); set local role authenticated;'
\set as_fin 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c4000000-0000-0000-0000-000000000006"}'', true); set local role authenticated;'

-- Keep the local seed's duos out of Discover.
update public.duos set status = 'paused' where status = 'active';

insert into auth.users (id, email)
select id, 'details-' || n || '@example.test'
from unnest(array[:ada, :bea, :cam, :dot, :eli, :fin]::uuid[]) with ordinality as t(id, n);
insert into public.profiles (id, first_name, gender_identity, interested_in)
select id, 'Person', '{woman}', '{woman}' from unnest(array[:bea, :cam, :dot, :eli]::uuid[]) as id;
insert into private.profile_sensitive (user_id, birthdate, location)
select id, (current_date - interval '25 years')::date, 'SRID=4326;POINT(-97.743 30.467)'::extensions.geography
from unnest(array[:bea, :cam, :dot, :eli]::uuid[]) as id;

-- One sign-up with everything filled in; each test changes one answer.
create function pg_temp.sign_up(
  p_age interval default interval '27 years',
  p_name text default 'Ada',
  p_gender text [] default '{woman}',
  p_height int default 168,
  p_city text default ' Austin, TX ',
  p_interests text [] default '{brunch,karaoke}',
  p_prompts jsonb default '[{"prompt":"ideal_double_date","answer":" Tacos, then karaoke. "}]',
  p_meet text [] default '{woman,man}',
  p_miles int default 10,
  p_looking_for text default 'fun',
  p_drinking text default 'socially',
  p_latitude double precision default 30.267153
) returns public.profiles
language sql
as $$
  select public.set_up_profile(
    p_first_name => p_name, p_birthdate => (current_date - p_age)::date, p_gender_identity => p_gender,
    p_show_gender => false, p_height_cm => p_height, p_city => p_city, p_latitude => p_latitude,
    p_longitude => -97.743057, p_interests => p_interests, p_prompts => p_prompts, p_interested_in => p_meet,
    p_age_min => 24, p_age_max => 34, p_max_distance_miles => p_miles, p_look_farther => false,
    p_looking_for => p_looking_for, p_drinking => p_drinking, p_kids => 'not_sure'
  )
$$;

-- ---------------------------------------------------------------------------
-- Lockdown
-- ---------------------------------------------------------------------------
select ok(
  not has_function_privilege('anon', p.oid, 'execute') and has_function_privilege('authenticated', p.oid, 'execute'),
  p.proname || ' is for signed-in people only'
)
from pg_proc as p
where p.pronamespace = 'public'::regnamespace
  and p.proname in ('my_profile', 'set_up_profile', 'edit_profile', 'my_discovery_settings')
order by p.proname;
select ok(not has_function_privilege('authenticated', p.oid, 'execute'), p.proname || ' cannot be called from the app')
from pg_proc as p
where p.pronamespace = 'private'::regnamespace and p.proname in ('save_profile_details', 'prompts_valid')
order by p.proname;
select ok(not has_column_privilege('authenticated', 'public.profiles', c, 'select'), c || ' cannot be read from the table')
from unnest(array['gender_identity', 'show_gender', 'interested_in', 'age_min', 'age_max', 'show_orientation']) as c;
select hasnt_column('public', 'profiles', 'looking_for', 'what someone is looking for isn''t on the public profile');

-- ---------------------------------------------------------------------------
-- Guards: a refused sign-up leaves nothing behind
-- ---------------------------------------------------------------------------
:as_fin
select throws_ok($$select pg_temp.sign_up(p_age => interval '17 years')$$, '22023', 'you must be 18 or older',
  'someone under 18 can''t sign up');
:as_ada
select throws_ok($$select pg_temp.sign_up(p_height => 90)$$, '22023', 'height must be 91 to 241 cm', 'too short is refused');
select throws_ok($$select pg_temp.sign_up(p_height => 242)$$, '22023', 'height must be 91 to 241 cm', 'too tall is refused');
select throws_ok($$select pg_temp.sign_up(p_city => '  ')$$, '22023', 'city must be 1 to 80 characters', 'a city is needed');
select throws_ok($$select pg_temp.sign_up(p_gender => '{}')$$, '22023', 'choose how you identify', 'a gender is needed');
select throws_ok($$select pg_temp.sign_up(p_meet => '{}')$$, '22023', 'choose who you want to meet',
  'who to meet is needed');
select throws_ok($$select pg_temp.sign_up(p_interests => '{brunch,trivia,karaoke,hiking,concerts,yoga}')$$, '22023',
  'pick up to 5 different interests', 'a sixth interest is refused');
select throws_ok($$select pg_temp.sign_up(p_interests => '{brunch,brunch}')$$, '22023',
  'pick up to 5 different interests', 'the same interest twice is refused');
select throws_ok($$select pg_temp.sign_up(p_interests => '{skydiving}')$$, '22023', 'invalid profile answer',
  'an interest that isn''t listed is refused');
select throws_ok($$select pg_temp.sign_up(p_drinking => 'constantly')$$, '22023', 'invalid profile answer',
  'a lifestyle answer that isn''t listed is refused');
select throws_ok($$select pg_temp.sign_up(p_looking_for => 'money')$$, '22023', 'invalid profile answer',
  'a goal that isn''t listed is refused');
select throws_ok($$select pg_temp.sign_up(p_looking_for => null)$$, '22023', 'choose what you are looking for',
  'a goal is needed');
select throws_ok($$select pg_temp.sign_up(p_miles => 7)$$, '22023', 'distance must be 5, 10, 25, 50 or 100 miles',
  'only the listed distances are allowed');
select throws_ok($$select pg_temp.sign_up(p_latitude => null)$$, '22023', 'latitude and longitude must be given together',
  'a location is needed');
select throws_ok(format('select pg_temp.sign_up(p_prompts => %L)', p), '22023',
  'answer 1 to 3 different prompts in up to 150 characters', why)
from (values
  ('[]', 'at least one prompt is needed'),
  ('[{"prompt":"best_story","answer":"  "}]', 'a blank answer is refused'),
  ('[{"prompt":"made_up","answer":"Hi"}]', 'a prompt that isn''t listed is refused'),
  ('[{"prompt":"best_story","answer":"Hi"},{"prompt":"best_story","answer":"Yo"}]', 'the same prompt twice is refused'),
  ('[{"prompt":"best_story","answer":"Hi","extra":1}]', 'extra fields are refused'),
  ('[{"prompt":"best_story","answer":5}]', 'an answer that isn''t text is refused'),
  ('{"prompt":"best_story","answer":"Hi"}', 'something that isn''t a list is refused'),
  (jsonb_build_array(jsonb_build_object('prompt', 'best_story', 'answer', repeat('a', 151)))::text,
    'an answer over 150 characters is refused')
) as t(p, why);
select throws_ok(
  $$select pg_temp.sign_up(p_prompts => '[{"prompt":"best_story","answer":"what a cunt"}]')$$,
  '22023', 'a prompt answer has a word that isn''t allowed', 'prompt answers go through the word filter');
select is((select count(*)::int from public.my_profile()), 0, 'a refused sign-up saves nothing');

-- ---------------------------------------------------------------------------
-- Signing up
-- ---------------------------------------------------------------------------
select is((select first_name from pg_temp.sign_up()), 'Ada', 'someone can sign up with every answer');
select results_eq(
  $$select gender_identity, show_gender, interested_in, height_cm, city, drinking, smoking, kids, interests, prompts
    from public.my_profile()$$,
  $$values ('{woman}'::text[], false, '{woman,man}'::text[], 168, 'Austin, TX', 'socially', null::text, 'not_sure',
    '{brunch,karaoke}'::text[], '[{"prompt":"ideal_double_date","answer":"Tacos, then karaoke."}]'::jsonb)$$,
  'every answer is saved, trimmed, and skipped ones stay empty'
);
select results_eq('select * from public.my_discovery_settings()', $$values (true, 10, false, 'fun')$$,
  'the location, distance and goal are saved privately');
select lives_ok('select pg_temp.sign_up()', 'signing up again after a lost reply works');

-- ---------------------------------------------------------------------------
-- Who can read what
-- ---------------------------------------------------------------------------
reset role;
insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_ab, :ada, :bea, :ada, 'Duo AB', 'pink', 'active', now()),
  (:duo_cd, :cam, :dot, :cam, 'Duo CD', 'blue', 'active', now());
insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved'
from unnest(array[:ada, :bea, :cam, :dot]::uuid[]) as id;

:as_bea
select is((select height_cm from public.profiles where id = :ada), 168, 'a duo partner can read the answers on the profile');
select throws_ok('select interested_in from public.profiles', '42501', null,
  'a duo partner can''t read who someone wants to meet');
select throws_ok('select * from public.profiles', '42501', null, 'or read every column at once');
select is((select id from public.my_profile()), :bea::uuid, 'my_profile returns only the caller''s own profile');
:as_eli
select is((select count(*)::int from public.profiles where id = :ada), 0, 'a stranger can''t read the profile');

-- ---------------------------------------------------------------------------
-- Looking a little farther. Cam and Dot are about 14 miles from Ada, who looks up to 10.
-- ---------------------------------------------------------------------------
reset role;
update private.profile_sensitive set location = null where user_id = :bea;
:as_ada
select is((select count(*)::int from public.discover_duos(:duo_ab)), 0, 'nobody is within 10 miles');

create function pg_temp.edit(
  p_farther boolean, p_latitude double precision default null, p_longitude double precision default null,
  p_goal text default 'serious'
) returns public.profiles
language sql
as $$
  select public.edit_profile(
    p_first_name => 'Ada', p_pronouns => '{she/her}', p_gender_identity => '{woman}', p_interested_in => '{woman}',
    p_age_min => 21, p_age_max => 40, p_bio => 'Hi', p_show_gender => true, p_height_cm => 170, p_city => 'Austin, TX',
    p_interests => '{yoga}', p_prompts => '[{"prompt":"best_story","answer":"Ask me"}]', p_look_farther => p_farther,
    p_looking_for => p_goal, p_latitude => p_latitude, p_longitude => p_longitude
  )
$$;
select is((select height_cm from pg_temp.edit(true)), 170, 'someone can edit every answer');
select results_eq(
  'select pronouns, show_gender, drinking, interests from public.my_profile()',
  $$values ('{she/her}'::text[], true, null::text, '{yoga}'::text[])$$,
  'the edits are saved, and a cleared answer is gone'
);
select results_eq(format('select duo_id, distance_miles from public.discover_duos(%L)', :duo_ab),
  format('values (%L::uuid, 14)', :duo_cd), 'with nobody close, Discover looks one step farther if that''s allowed');
select throws_ok('select pg_temp.edit(true, 40.7, -74.0)', '54000', 'location changed too recently',
  'moving city twice in 15 minutes is refused');

-- ---------------------------------------------------------------------------
-- Export and deletion
-- ---------------------------------------------------------------------------
select ok(
  (select e -> 'profile' ->> 'height_cm' = '170' and e -> 'profile' -> 'prompts' -> 0 ->> 'answer' = 'Ask me'
    and e -> 'sensitive' ->> 'looking_for' = 'serious' from public.export_my_data() as e),
  'the data export includes the new answers'
);
reset role;
update public.profiles set deleted_at = now() where id = :ada;
insert into private.account_deletions (user_id) values (:ada);
select lives_ok('select private.erase_deleted_accounts()', 'the nightly erase runs');
select results_eq(
  format('select height_cm, kids, interests, prompts from public.profiles where id = %L', :ada),
  $$values (null::int, null::text, '{}'::text[], '[]'::jsonb)$$, 'and clears the new answers');

select * from finish();
rollback;
