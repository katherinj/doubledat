-- Local development seed: fake users only. Never real people, never used outside local.
-- Emails use the reserved .test domain so nothing can ever be delivered.

-- Users are created the way Supabase Auth creates them (confirmed email, an email identity, empty
-- token strings instead of nulls) so they can sign in locally with an email code from Mailpit.
with seed_users (id, email) as (values
  ('a0000000-0000-0000-0000-000000000001'::uuid, 'kat@example.test'),
  ('a0000000-0000-0000-0000-000000000002'::uuid, 'maya@example.test'),
  ('a0000000-0000-0000-0000-000000000003'::uuid, 'jess@example.test'),
  ('a0000000-0000-0000-0000-000000000004'::uuid, 'priya@example.test'),
  ('a0000000-0000-0000-0000-000000000005'::uuid, 'rio@example.test'),
  ('a0000000-0000-0000-0000-000000000006'::uuid, 'noor@example.test'),
  ('a0000000-0000-0000-0000-000000000007'::uuid, 'lou@example.test'),
  ('a0000000-0000-0000-0000-000000000008'::uuid, 'dev@example.test')
)
insert into auth.users (
  instance_id, id, aud, role, email, email_confirmed_at, created_at, updated_at,
  raw_app_meta_data, raw_user_meta_data,
  confirmation_token, recovery_token, email_change_token_new, email_change_token_current,
  email_change, phone_change, phone_change_token, reauthentication_token
)
select
  '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', email, now(), now(), now(),
  '{"provider": "email", "providers": ["email"]}', '{}',
  '', '', '', '', '', '', '', ''
from seed_users;

insert into auth.identities (provider_id, user_id, identity_data, provider, created_at, updated_at)
select u.id::text, u.id, jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
  'email', now(), now()
from auth.users u
where u.email like '%@example.test';

insert into public.profiles (id, first_name, pronouns, gender_identity, interested_in, age_min, age_max, bio, city) values
  ('a0000000-0000-0000-0000-000000000001', 'Kat', '{she/her}', '{woman}', '{woman,nonbinary}', 21, 32, 'Tacos and trivia', 'Austin'),
  ('a0000000-0000-0000-0000-000000000002', 'Maya', '{she/her}', '{woman}', '{man}', 22, 30, 'Rock climbing, bad puns', 'Austin'),
  ('a0000000-0000-0000-0000-000000000003', 'Jess', '{she/her}', '{woman}', '{woman}', 21, 30, 'Karaoke regular', 'Austin'),
  ('a0000000-0000-0000-0000-000000000004', 'Priya', '{she/they}', '{woman,nonbinary}', '{woman,man,nonbinary}', 21, 35, 'Board games and brunch', 'Austin'),
  ('a0000000-0000-0000-0000-000000000005', 'Rio', '{he/him}', '{man}', '{woman}', 22, 32, 'Vinyl and late-night tacos', 'Austin'),
  ('a0000000-0000-0000-0000-000000000006', 'Noor', '{she/they}', '{woman,nonbinary}', '{woman}', 22, 32, 'Plant parent, trivia captain', 'Austin'),
  ('a0000000-0000-0000-0000-000000000007', 'Lou', '{she/her}', '{woman}', '{woman}', 21, 34, 'Dog park regular', 'Austin'),
  ('a0000000-0000-0000-0000-000000000008', 'Dev', '{he/him}', '{man}', '{woman}', 21, 34, 'Will cook for compliments', 'Austin');

insert into private.profile_sensitive (user_id, birthdate, location) values
  ('a0000000-0000-0000-0000-000000000001', date '2000-03-14', 'SRID=4326;POINT(-97.743 30.267)'),
  ('a0000000-0000-0000-0000-000000000002', date '2001-07-02', 'SRID=4326;POINT(-97.741 30.281)'),
  ('a0000000-0000-0000-0000-000000000003', date '1999-11-20', 'SRID=4326;POINT(-97.752 30.259)'),
  ('a0000000-0000-0000-0000-000000000004', date '2000-01-08', 'SRID=4326;POINT(-97.730 30.290)'),
  ('a0000000-0000-0000-0000-000000000005', date '1999-05-17', 'SRID=4326;POINT(-97.760 30.270)'),
  ('a0000000-0000-0000-0000-000000000006', date '2000-09-30', 'SRID=4326;POINT(-97.745 30.300)'),
  ('a0000000-0000-0000-0000-000000000007', date '1998-02-11', 'SRID=4326;POINT(-97.700 30.250)'),
  ('a0000000-0000-0000-0000-000000000008', date '1998-12-03', 'SRID=4326;POINT(-97.705 30.255)');

-- Four active duos with their colors unlocked. Kat & Maya and Jess & Priya each see Sunday Funday and
-- Park Pals in Discover (but not each other: no pairing works for all four).
insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  ('d0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002',
   'a0000000-0000-0000-0000-000000000001', 'The Taco Twins', 'pink', 'active', now()),
  ('d0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000004',
   'a0000000-0000-0000-0000-000000000003', 'Karaoke Queens', 'blue', 'active', now()),
  ('d0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000005', 'a0000000-0000-0000-0000-000000000006',
   'a0000000-0000-0000-0000-000000000005', 'Sunday Funday', 'mint', 'active', now()),
  ('d0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000007', 'a0000000-0000-0000-0000-000000000008',
   'a0000000-0000-0000-0000-000000000007', 'Park Pals', 'lavender', 'active', now());

insert into public.unlocked_colors (user_id, color, source_duo) values
  ('a0000000-0000-0000-0000-000000000001', 'pink', 'd0000000-0000-0000-0000-000000000001'),
  ('a0000000-0000-0000-0000-000000000002', 'pink', 'd0000000-0000-0000-0000-000000000001'),
  ('a0000000-0000-0000-0000-000000000003', 'blue', 'd0000000-0000-0000-0000-000000000002'),
  ('a0000000-0000-0000-0000-000000000004', 'blue', 'd0000000-0000-0000-0000-000000000002'),
  ('a0000000-0000-0000-0000-000000000005', 'mint', 'd0000000-0000-0000-0000-000000000003'),
  ('a0000000-0000-0000-0000-000000000006', 'mint', 'd0000000-0000-0000-0000-000000000003'),
  ('a0000000-0000-0000-0000-000000000007', 'lavender', 'd0000000-0000-0000-0000-000000000004'),
  ('a0000000-0000-0000-0000-000000000008', 'lavender', 'd0000000-0000-0000-0000-000000000004');

update public.profiles set background_color = 'pink' where id = 'a0000000-0000-0000-0000-000000000001';
