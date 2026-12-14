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

-- ===========================================================================
-- A generated community so the local app feels lived in: 250 more fake people around Austin,
-- about 130 duos, and the likes, vetoes, passes, matches and blocks between them.
-- Deterministic: the same seed value gives the same data on every reset.
-- Generated people sign in like the others, e.g. ava1@example.test (name + number).
-- ===========================================================================
select setseed(0.4242);

create temporary table seed_people as
with base as (
  select
    n,
    ('b0000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid as id,
    -- Every third neighbour pair is a woman who dates women and a man who dates women, in their twenties:
    -- a common kind of friend duo, and one the Taco Twins (Kat and Maya) can match with.
    n <= 220 and ((n + 1) / 2) % 3 = 0 as mixed_pair,
    case when n <= 220 and ((n + 1) / 2) % 3 = 0 then case when n % 2 = 1 then 'woman' else 'man' end
      when n % 20 < 9 then 'woman' when n % 20 < 18 then 'man' else 'nonbinary' end as gender,
    random() as r_interest, random() as r_pronoun, random() as r_age, random() as r_range,
    random() as r_bio, random() as r_city, random() as r_lat, random() as r_lng, random() as r_days
  from generate_series(1, 250) as n
)
select
  b.n, b.id, b.gender,
  case b.gender
    when 'woman' then (array['Ava','Sofia','Zoe','Leah','Mia','Hana','Camila','Aaliyah','Grace','Nina','Elena',
      'Imani','Rosa','Tess','Yara','Mei','Lena','Ivy','Daniela','Amara','Chloe','Isla','Keiko','Lucia','Maren',
      'Nadia','Olive','Ruth','Sana','Talia','Uma','Vera','Ximena','Yasmin','Zara','Bea','Cora','Dina','Fern','June'])[1 + b.n % 40]
    when 'man' then (array['Leo','Marcus','Diego','Sam','Theo','Omar','Jamal','Ethan','Kai','Luca','Mateo','Noah',
      'Owen','Raj','Andre','Ben','Caleb','Darius','Eli','Felix','Gabe','Hiro','Isaac','Jonah','Kofi','Liam','Milo',
      'Nico','Oscar','Pablo','Ravi','Silas','Tomas','Victor','Wes','Xavier','Yusuf','Zane','Arjun','Bruno'])[1 + b.n % 40]
    else (array['Alex','Rowan','Sage','River','Jules','Robin','Ash','Ellis','Kit','Remy','Sky','Emery','Phoenix',
      'Marlowe','Indigo','Arden'])[1 + b.n % 16]
  end as first_name,
  case when b.mixed_pair then case b.gender when 'woman' then '{woman,nonbinary}'::text[] else '{woman}' end
  else case b.gender
    when 'woman' then case when b.r_interest < 0.55 then '{man}'::text[] when b.r_interest < 0.75 then '{woman}'
      when b.r_interest < 0.9 then '{woman,nonbinary}' else '{woman,man,nonbinary}' end
    when 'man' then case when b.r_interest < 0.65 then '{woman}'::text[] when b.r_interest < 0.85 then '{man}'
      else '{woman,man,nonbinary}' end
    else case when b.r_interest < 0.5 then '{woman,man,nonbinary}'::text[] when b.r_interest < 0.75
      then '{woman,nonbinary}' else '{man,nonbinary}' end
  end end as interested_in,
  case b.gender
    when 'woman' then case when b.r_pronoun < 0.85 then '{she/her}'::text[] else '{she/they}' end
    when 'man' then case when b.r_pronoun < 0.9 then '{he/him}'::text[] else '{he/they}' end
    else case when b.r_pronoun < 0.8 then '{they/them}'::text[] else '{they/she}' end
  end as pronouns,
  case when b.mixed_pair then 23 + floor(b.r_age * 8)::int else 21 + floor(b.r_age * 17)::int end as age,
  b.r_range,
  (array['Taco crawl enthusiast','Trivia night ringer','Will try any hot sauce once','Dog parent, cat curious',
    'Climbing gym regular','Big on board games','Brunch is a personality','Live music most weekends',
    'Learning to make pasta from scratch','Kayaking on Lady Bird Lake','Bookstore wanderer','Karaoke: power ballads only',
    'Thrift store treasure hunter','Sunrise runner, sunset patio sitter','Amateur astronomer','Pottery class dropout',
    'Plant parent of 30+','Pickleball convert','Film photography nerd','Always down for mini golf',
    'Bad at bowling, great at cheering','Coffee snob in recovery','Salsa dancing on Thursdays','Swims at Barton Springs year round',
    'Podcasts and long walks','Cooks for friends every Sunday','Escape room strategist','Food truck completionist',
    'Into vinyl and record fairs','Weekend road tripper','Comedy show regular','Learning Portuguese',
    'Painting badly, happily','Craft beer and craft fairs','Yoga, then tacos','Quiz show contestant someday',
    'Bikes everywhere','Museum on rainy days','Two left feet, one big heart','Baker of questionable bread'])[1 + floor(b.r_bio * 40)::int] as bio,
  c.city, c.lat + (b.r_lat - 0.5) * 0.06 as lat, c.lng + (b.r_lng - 0.5) * 0.06 as lng,
  now() - make_interval(days => floor(b.r_days * 120)::int) as joined_at
from base as b
cross join lateral (
  select * from (values
    (0.00, 'Austin', 30.267, -97.743), (0.55, 'Round Rock', 30.508, -97.678), (0.65, 'Pflugerville', 30.439, -97.620),
    (0.73, 'Cedar Park', 30.505, -97.820), (0.81, 'Georgetown', 30.633, -97.677), (0.88, 'Buda', 30.085, -97.840),
    (0.94, 'San Marcos', 29.883, -97.941)
  ) as v (from_r, city, lat, lng)
  where v.from_r <= b.r_city
  order by v.from_r desc
  limit 1
) as c;

insert into auth.users (
  instance_id, id, aud, role, email, email_confirmed_at, created_at, updated_at,
  raw_app_meta_data, raw_user_meta_data,
  confirmation_token, recovery_token, email_change_token_new, email_change_token_current,
  email_change, phone_change, phone_change_token, reauthentication_token
)
select
  '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated',
  lower(first_name) || n || '@example.test', joined_at, joined_at, joined_at,
  '{"provider": "email", "providers": ["email"]}', '{}',
  '', '', '', '', '', '', '', ''
from seed_people;

insert into auth.identities (provider_id, user_id, identity_data, provider, created_at, updated_at)
select u.id::text, u.id, jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
  'email', u.created_at, u.created_at
from auth.users as u
join seed_people as p on p.id = u.id;

insert into public.profiles (
  id, first_name, pronouns, gender_identity, interested_in, age_min, age_max, bio, city, created_at, updated_at
)
select
  id, first_name, pronouns, array[gender], interested_in,
  greatest(21, age - 3 - floor(r_range * 4)::int), least(45, age + 3 + floor(r_range * 7)::int),
  bio, city, joined_at, joined_at
from seed_people;

insert into private.profile_sensitive (user_id, birthdate, orientation, location)
select
  id,
  (current_date - make_interval(years => age, days => (n * 37) % 300))::date,
  case
    when cardinality(interested_in) > 1 then case when n % 3 = 0 then '{queer}'::text[] when n % 3 = 1 then '{bisexual}'
      else '{pansexual}' end
    when interested_in = array[gender] then case gender when 'woman' then '{lesbian}'::text[] when 'man' then '{gay}'
      else '{queer}' end
    else '{straight}'
  end,
  extensions.st_setsrid(extensions.st_makepoint(round(lng::numeric, 3), round(lat::numeric, 3)), 4326)::extensions.geography
from seed_people;

-- Everyone has one approved photo, so Discover (which needs an approved photo for both people) is full.
-- The files themselves are generated pastel tiles, uploaded by tool/seed_photos.sh after a reset.
insert into public.photos (user_id, path, position, status, reviewed_at)
select id, id::text || '/' || md5(id::text || '-photo-1')::uuid::text || '.jpg', 1, 'approved', now()
from public.profiles;

-- Duos: neighbours pair up (1+2, 3+4 ... 219+220); people 1-20 start a second duo with 221-240 and
-- people 21-30 a third... so some people use 2 or 3 of their 3 duo slots. 241-250 are mid-setup (pending).
create temporary table seed_duos as
with pairs as (
  select k as k, 2 * k - 1 as x, 2 * k as y from generate_series(1, 110) as k
  union all select 110 + k, k, 220 + k from generate_series(1, 20) as k
  union all select 130 + k, 20 + k, 10 + k from generate_series(1, 10) as k
  union all select 140 + k, 240 + 2 * k - 1, 240 + 2 * k from generate_series(1, 5) as k
)
select
  pr.k,
  ('d1000000-0000-0000-0000-' || lpad(pr.k::text, 12, '0'))::uuid as id,
  least(px.id, py.id) as member_a, greatest(px.id, py.id) as member_b, px.id as invited_by,
  case when pr.k > 140 then 'pending'::public.duo_status when pr.k % 29 = 0 then 'paused'
    when pr.k % 41 = 0 then 'dissolved' else 'active' end as status,
  greatest(px.joined_at, py.joined_at) + make_interval(days => pr.k % 5) as made_at,
  random() as r_name, random() as r_color, random() as r_hang
from pairs as pr
join seed_people as px on px.n = pr.x
join seed_people as py on py.n = pr.y;

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, group_hang_ok, created_at, activated_at, dissolved_at)
select
  id, member_a, member_b, invited_by,
  case when status = 'pending' or r_name >= 0.75 then null
    else (array['Brunch Bunch','Trivia Titans','Taco Tuesday Crew','The Night Owls','Patio Season','Two Left Feet',
      'Hot Sauce Society','Vinyl Hunters','Sunset Chasers','The Plant Parents','Karaoke Chaos','Dumpling Duo',
      'Thrift Squad','Mini Golf Menaces','Board Game Bosses','The Early Birds','Salsa & Chips','Road Trip Radio',
      'Lake Day Legends','Pickleball Pals','Food Truck Finders','The Overthinkers','Sweet Tooth Society',
      'Comedy Club Regulars','Bike Lane Buddies','Escape Artists','Coffee Run Club','The Wildcards',
      'Second Breakfast','Rooftop Regulars'])[1 + floor(r_name * 40)::int % 30] end,
  case when status = 'pending' then null
    else (array['pink','blue','mint','peach','lavender','butter'])[1 + floor(r_color * 6)::int] end,
  status,
  r_hang < 0.3,
  made_at,
  case when status = 'pending' then null else made_at + interval '1 hour' end,
  case when status = 'dissolved' then made_at + interval '20 days' end
from seed_duos;

-- Kat's second duo, so the duo switcher has something to switch to.
insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  ('d0000000-0000-0000-0000-000000000005', 'a0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000007',
   'a0000000-0000-0000-0000-000000000001', 'Brunch Club', 'mint', 'active', now() - interval '3 days');

-- Every member of a duo that got a color unlocked it, and keeps it even if the duo is paused or dissolved.
insert into public.unlocked_colors (user_id, color, source_duo, unlocked_at)
select m.user_id, d.color, d.id, coalesce(d.activated_at, now())
from public.duos as d
cross join lateral (values (d.member_a), (d.member_b)) as m (user_id)
where d.color is not null
on conflict (user_id, color) do nothing;

-- A few blocks between strangers, so blocked duos stay out of each other's Discover.
insert into public.blocks (blocker, blocked)
select a.id, b.id
from seed_people as a
join seed_people as b on b.n = a.n + 7
where a.n in (12, 58, 133, 190);

-- Likes between compatible duos: each active duo likes up to 4 of them. Most are older and active
-- (veto window over); some are still in their veto window; a few were vetoed or expired.
create temporary table seed_likes as
select l.*, random() as r_state, random() as r_age, random() as r_who
from (
  select d.id as from_duo, o.id as to_duo, d.member_a, d.member_b,
    row_number() over (partition by d.id order by random()) as rn
  from public.duos as d
  join public.duos as o on o.id <> d.id and o.status = 'active'
  where d.status = 'active'
    and d.id not in ('d0000000-0000-0000-0000-000000000001', 'd0000000-0000-0000-0000-000000000005')
    and o.id not in ('d0000000-0000-0000-0000-000000000001', 'd0000000-0000-0000-0000-000000000005')
    and private.duo_visible(d.id, o.id)
) as l
where l.rn <= 4;

insert into public.duo_likes (from_duo, to_duo, liked_by, status, veto_deadline, created_at, decided_at)
select
  from_duo, to_duo, case when r_who < 0.5 then member_a else member_b end,
  s.status, s.made + interval '24 hours', s.made,
  case when s.status in ('active', 'vetoed', 'expired') then s.made + interval '24 hours' * (0.2 + r_state) end
from seed_likes
cross join lateral (
  select
    case when r_state < 0.15 then 'pending_veto'::public.like_status when r_state < 0.2 then 'vetoed'
      when r_state < 0.23 then 'expired' else 'active' end as status,
    case when r_state < 0.15 then now() - make_interval(mins => floor(r_age * 1380)::int)
      else now() - make_interval(days => 2 + floor(r_age * 25)::int) end as made
) as s
on conflict (from_duo, to_duo) do nothing;

-- Passes: duos that skipped a few of the duos they could see.
insert into public.passes (from_duo, to_duo, passed_by, created_at)
select from_duo, to_duo, member_a, now() - interval '3 days'
from (
  select d.id as from_duo, o.id as to_duo, d.member_a,
    row_number() over (partition by d.id order by random()) as rn
  from public.duos as d
  join public.duos as o on o.id <> d.id and o.status = 'active'
  where d.status = 'active' and d.id::text like 'd1%' and o.id::text like 'd1%'
    and not exists (select 1 from public.duo_likes as l where l.from_duo = d.id and l.to_duo = o.id)
    and private.duo_visible(d.id, o.id)
) as p
where p.rn <= 2
on conflict do nothing;

-- ===========================================================================
-- Kat's view (Taco Twins with Maya), so every Inbox section has something in it:
-- 3 matches, 2 likes waiting on Kat's OK, 1 waiting on Maya, 1 waiting on the other duo,
-- and 3 duos that already like the Taco Twins (liking one back can turn into a match).
-- ===========================================================================
create temporary table seed_kat as
select o.id, row_number() over (order by o.id) as rn
from public.duos as o
where o.status = 'active' and o.id::text like 'd1%'
  and private.duo_visible('d0000000-0000-0000-0000-000000000001', o.id)
  and not exists (select 1 from public.duo_likes as l where l.to_duo = o.id and l.from_duo = 'd0000000-0000-0000-0000-000000000001');

insert into public.duo_likes (from_duo, to_duo, liked_by, status, veto_deadline, created_at, decided_at)
select from_duo, to_duo, liked_by, status::public.like_status, made + interval '24 hours', made,
  case when status = 'active' then made + interval '24 hours' end
from (
  select 'd0000000-0000-0000-0000-000000000001'::uuid as from_duo, k.id as to_duo,
    case when k.rn in (4, 5) then 'a0000000-0000-0000-0000-000000000002'::uuid
      else 'a0000000-0000-0000-0000-000000000001'::uuid end as liked_by,
    case when k.rn between 4 and 6 then 'pending_veto' else 'active' end as status,
    case k.rn when 4 then now() - interval '5 hours' when 5 then now() - interval '19 hours'
      when 6 then now() - interval '6 hours' else now() - make_interval(days => k.rn::int + 1) end as made
  from seed_kat as k
  where k.rn <= 7
  union all
  -- The other side of the 3 matches, plus 3 duos that liked the Taco Twins first.
  select k.id, 'd0000000-0000-0000-0000-000000000001', d.member_a, 'active',
    now() - make_interval(days => k.rn::int + 2)
  from seed_kat as k
  join public.duos as d on d.id = k.id
  where k.rn <= 3 or k.rn between 8 and 10
) as x
on conflict (from_duo, to_duo) do update
  set status = excluded.status, liked_by = excluded.liked_by, created_at = excluded.created_at,
    veto_deadline = excluded.veto_deadline, decided_at = excluded.decided_at;

-- Mutual active likes become matches through the app's own matching code, which also unlocks the
-- mixed color for all four people.
do $$
declare
  v_like uuid;
begin
  for v_like in
    select l.id from public.duo_likes as l
    where l.status = 'active' and l.from_duo < l.to_duo
      and exists (
        select 1 from public.duo_likes as r
        where r.from_duo = l.to_duo and r.to_duo = l.from_duo and r.status = 'active'
      )
    order by l.created_at
  loop
    perform private.try_match(v_like);
  end loop;
end;
$$;

-- Matches and their unlocks happened when the later of the two likes went through.
update public.matches as m
set created_at = coalesce((
  select max(coalesce(l.decided_at, l.created_at)) from public.duo_likes as l
  where (l.from_duo, l.to_duo) in ((m.duo_low, m.duo_high), (m.duo_high, m.duo_low))
), m.created_at);
update public.unlocked_colors as u set unlocked_at = m.created_at
from public.matches as m where u.source_match = m.id;

-- One match that later ended, to show unlocks stay after an unmatch.
update public.matches
set status = 'ended', ended_at = created_at + interval '2 days', ended_by = (select member_a from public.duos where id = duo_low)
where id = (select id from public.matches where duo_low::text like 'd1%' order by created_at, id limit 1);

-- About half the people picked an unlocked color as their background, some of them a mix.
update public.profiles as p
set background_color = (
  select u.color from public.unlocked_colors as u where u.user_id = p.id order by u.unlocked_at desc, u.color limit 1
)
where p.id in (select id from seed_people where n % 2 = 0)
  and exists (select 1 from public.unlocked_colors as u where u.user_id = p.id);

-- ===========================================================================
-- Group chats: a short conversation in most active matches, oldest first so ids follow time.
-- Kat's three Taco Twins matches show each Inbox state: the newest one has no messages yet (a new match),
-- the oldest ends with two unread messages from the other duo, and the middle one ends with Kat.
-- ===========================================================================
create temporary table seed_chat_lines (n int, body text);
insert into seed_chat_lines (n, body)
select row_number() over (), body from unnest(array[
  'Hey! Love that you two are trivia people too',
  'Okay this match makes so much sense',
  'Taco crawl this weekend? We have a route',
  'We''re so in. Who picks the spot?',
  'Saturday works for us! Sunday is iffy',
  'Have you been to the new food truck park on East 6th?',
  'Not yet but it''s on the list',
  'Karaoke or bowling? Be honest',
  'Karaoke, obviously. We have a duet ready',
  'Ha, that''s a bold claim',
  'Brunch Sunday at 11?',
  'Perfect, we''ll grab a table',
  'Is anyone vegetarian? Asking for planning reasons',
  'One of us is! Anywhere with good tacos works',
  'Mini golf then patio drinks?',
  'That sounds like the perfect night',
  'Running 10 min late, save us a spot',
  'No rush, we just got here',
  'That was so fun last night',
  'Same time next week?',
  'We found a trivia night on Thursdays',
  'Count us in',
  'Okay who''s bringing the board games',
  'We have Codenames and too many opinions'
]) as body;

insert into public.messages (match_id, sender_id, body, created_at)
select c.match_id, c.sender, l.body, c.sent_at
from (
  select
    m.id as match_id,
    (array[da.member_a, da.member_b, db.member_a, db.member_b])[1 + (i + ascii(right(m.id::text, 1))) % 4] as sender,
    1 + (i + ascii(right(m.id::text, 2))) % 24 as line,
    least(m.created_at + make_interval(mins => i * 47), now() - make_interval(mins => (12 - i) * 5)) as sent_at,
    i
  from public.matches as m
  join public.duos as da on da.id = m.duo_low
  join public.duos as db on db.id = m.duo_high
  cross join lateral generate_series(1, 3 + ascii(right(m.id::text, 1)) % 8) as i
  where m.status = 'active'
    and m.id <> (
      select id from public.matches where 'd0000000-0000-0000-0000-000000000001' in (duo_low, duo_high)
      order by created_at desc, id limit 1
    )
) as c
join seed_chat_lines as l on l.n = c.line
order by c.sent_at, c.match_id, c.i;

-- In the middle Taco Twins match, Kat has the last word.
insert into public.messages (match_id, sender_id, body, created_at)
select id, 'a0000000-0000-0000-0000-000000000001', 'See you all Saturday!', now() - interval '20 minutes'
from public.matches where 'd0000000-0000-0000-0000-000000000001' in (duo_low, duo_high) and status = 'active'
order by created_at desc, id offset 1 limit 1;

-- In the oldest one, the other duo wrote twice since Kat last looked.
insert into public.messages (match_id, sender_id, body, created_at)
select m.id, o.member_a, x.body, now() - x.ago
from (
  select id, case when duo_low = 'd0000000-0000-0000-0000-000000000001' then duo_high else duo_low end as other
  from public.matches where 'd0000000-0000-0000-0000-000000000001' in (duo_low, duo_high) and status = 'active'
  order by created_at, id limit 1
) as m
join public.duos as o on o.id = m.other
cross join (values ('Found a trivia night on Thursdays!', interval '9 minutes'), ('You two in?', interval '8 minutes')) as x (body, ago);

-- Everyone has read their chats, except that a third of people are one message behind, and Kat hasn't seen
-- the two newest messages in that oldest Taco Twins chat.
insert into public.chat_reads (match_id, user_id, last_read_message_id)
select m.id, u.user_id,
  case
    when u.user_id = 'a0000000-0000-0000-0000-000000000001' and m.id = (
      select id from public.matches where 'd0000000-0000-0000-0000-000000000001' in (duo_low, duo_high)
        and status = 'active' order by created_at, id limit 1
    ) then (select max(id) from public.messages where match_id = m.id) - 2
    when u.user_id <> 'a0000000-0000-0000-0000-000000000001' and ascii(right(u.user_id::text, 1)) % 3 = 0
      then (select max(id) from public.messages where match_id = m.id) - 1
    else (select max(id) from public.messages where match_id = m.id)
  end
from public.matches as m
join public.duos as da on da.id = m.duo_low
join public.duos as db on db.id = m.duo_high
cross join lateral unnest(array[da.member_a, da.member_b, db.member_a, db.member_b]) as u (user_id)
where m.status = 'active' and exists (select 1 from public.messages where match_id = m.id);

-- The ended match ended badly: a rude message, then an unmatch and an open report about that message. The open
-- report keeps this chat past the 30-day purge (safety slice), so the safety team can still read it.
insert into public.messages (match_id, sender_id, body, created_at)
select m.id, x.sender, x.body, m.ended_at - x.before
from public.matches as m
join public.duos as da on da.id = m.duo_low
join public.duos as db on db.id = m.duo_high
cross join lateral (
  values (da.member_a, 'Hi! Love your photos', interval '3 hours'),
         (db.member_b, 'Honestly your duo is a joke', interval '2 hours')
) as x (sender, body, before)
where m.status = 'ended';

insert into private.reports (reporter, target_type, target_user, target_message, message_body, match_id, reason, created_at)
select m.ended_by, 'message', msg.sender_id, msg.id, msg.body, m.id, 'harassment', m.ended_at
from public.matches as m
join public.messages as msg on msg.match_id = m.id and msg.body = 'Honestly your duo is a joke'
where m.status = 'ended';

drop table seed_people, seed_duos, seed_likes, seed_kat, seed_chat_lines;
