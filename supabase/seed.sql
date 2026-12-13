-- Local development seed: fake users only. Never real people, never used outside local.
-- Emails use the reserved .test domain so nothing can ever be delivered.

insert into auth.users (id, email) values
  ('a0000000-0000-0000-0000-000000000001', 'kat@example.test'),
  ('a0000000-0000-0000-0000-000000000002', 'maya@example.test'),
  ('a0000000-0000-0000-0000-000000000003', 'jess@example.test'),
  ('a0000000-0000-0000-0000-000000000004', 'priya@example.test');

insert into public.profiles (id, first_name, pronouns, gender_identity, interested_in, age_min, age_max, bio, city) values
  ('a0000000-0000-0000-0000-000000000001', 'Kat', '{she/her}', '{woman}', '{woman,non-binary}', 21, 32, 'Tacos and trivia', 'Austin'),
  ('a0000000-0000-0000-0000-000000000002', 'Maya', '{she/her}', '{woman}', '{man}', 22, 30, 'Rock climbing, bad puns', 'Austin'),
  ('a0000000-0000-0000-0000-000000000003', 'Jess', '{she/her}', '{woman}', '{woman}', 21, 30, 'Karaoke regular', 'Austin'),
  ('a0000000-0000-0000-0000-000000000004', 'Priya', '{she/they}', '{woman,non-binary}', '{woman,man,non-binary}', 21, 35, 'Board games and brunch', 'Austin');

insert into private.profile_sensitive (user_id, birthdate, location) values
  ('a0000000-0000-0000-0000-000000000001', date '2000-03-14', 'SRID=4326;POINT(-97.743 30.267)'),
  ('a0000000-0000-0000-0000-000000000002', date '2001-07-02', 'SRID=4326;POINT(-97.741 30.281)'),
  ('a0000000-0000-0000-0000-000000000003', date '1999-11-20', 'SRID=4326;POINT(-97.752 30.259)'),
  ('a0000000-0000-0000-0000-000000000004', date '2000-01-08', 'SRID=4326;POINT(-97.730 30.290)');

-- Two active duos: Kat & Maya (pink) and Jess & Priya (blue), with their colors unlocked.
insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  ('d0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002',
   'a0000000-0000-0000-0000-000000000001', 'The Taco Twins', 'pink', 'active', now()),
  ('d0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000004',
   'a0000000-0000-0000-0000-000000000003', 'Karaoke Queens', 'blue', 'active', now());

insert into public.unlocked_colors (user_id, color, source_duo) values
  ('a0000000-0000-0000-0000-000000000001', 'pink', 'd0000000-0000-0000-0000-000000000001'),
  ('a0000000-0000-0000-0000-000000000002', 'pink', 'd0000000-0000-0000-0000-000000000001'),
  ('a0000000-0000-0000-0000-000000000003', 'blue', 'd0000000-0000-0000-0000-000000000002'),
  ('a0000000-0000-0000-0000-000000000004', 'blue', 'd0000000-0000-0000-0000-000000000002');

update public.profiles set background_color = 'pink' where id = 'a0000000-0000-0000-0000-000000000001';
