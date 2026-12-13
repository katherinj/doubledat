begin;
create extension if not exists pgtap with schema extensions;

select plan(54);

-- ---------------------------------------------------------------------------
-- Fixtures: fake people with profiles, plus one signed-up user with no profile yet.
-- ---------------------------------------------------------------------------
\set kat '''10000000-0000-0000-0000-000000000001'''
\set maya '''10000000-0000-0000-0000-000000000002'''
\set jess '''10000000-0000-0000-0000-000000000003'''
\set priya '''10000000-0000-0000-0000-000000000004'''
\set sam '''10000000-0000-0000-0000-000000000005'''
\set theo '''10000000-0000-0000-0000-000000000006'''
\set noprofile '''10000000-0000-0000-0000-000000000008'''

\set as_kat 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"10000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_maya 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"10000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_jess 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"10000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_priya 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"10000000-0000-0000-0000-000000000004"}'', true); set local role authenticated;'
\set as_sam 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"10000000-0000-0000-0000-000000000005"}'', true); set local role authenticated;'
\set as_theo 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"10000000-0000-0000-0000-000000000006"}'', true); set local role authenticated;'
\set as_noprofile 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"10000000-0000-0000-0000-000000000008"}'', true); set local role authenticated;'
\set as_owner 'reset role;'

insert into auth.users (id, email) values
  (:kat, 'duos-kat@example.test'),
  (:maya, 'duos-maya@example.test'),
  (:jess, 'duos-jess@example.test'),
  (:priya, 'duos-priya@example.test'),
  (:sam, 'duos-sam@example.test'),
  (:theo, 'duos-theo@example.test'),
  (:noprofile, 'duos-noprofile@example.test');

insert into public.profiles (id, first_name) values
  (:kat, 'Kat'), (:maya, 'Maya'), (:jess, 'Jess'), (:priya, 'Priya'), (:sam, 'Sam'), (:theo, 'Theo');

-- Kat and Jess already have an active blue duo.
insert into public.duos (member_a, member_b, invited_by, name, color, status, activated_at)
values (:kat, :jess, :jess, 'Brunch Club', 'blue', 'active', now());

-- Mix hex helper (as owner only): rounded channel average of two hex colors, half up.
create function pg_temp.mix_hex(a text, b text) returns text language sql immutable as $$
  select '#' || string_agg(
    upper(lpad(to_hex(((('x' || substr(a, i, 2))::bit(8)::int + ('x' || substr(b, i, 2))::bit(8)::int + 1) / 2)), 2, '0')),
    '' order by i)
  from unnest(array[2, 4, 6]) as i
$$;

-- ---------------------------------------------------------------------------
-- Colors reference data
-- ---------------------------------------------------------------------------
select is((select count(*)::int from public.colors), 22, 'there are 22 colors: white, 6 duo colors and 15 mixes');
select is((select count(*)::int from public.colors where kind = 'duo'), 6, 'there are 6 duo colors');
select is(
  (select count(*)::int from public.colors m
   join public.colors a on a.key = m.parent_low and a.kind = 'duo'
   join public.colors b on b.key = m.parent_high and b.kind = 'duo'
   where m.kind = 'mix'),
  15,
  'every pair of duo colors has exactly one named mix'
);
select is(
  (select count(*)::int from public.colors m
   join public.colors a on a.key = m.parent_low
   join public.colors b on b.key = m.parent_high
   where m.hex <> pg_temp.mix_hex(a.hex, b.hex)),
  0,
  'every mix hex is the rounded average of its two duo colors'
);
select is(
  (select name from public.colors where parent_low = 'blue' and parent_high = 'pink'),
  'Cotton candy',
  'pink and blue mix to Cotton candy'
);

-- ---------------------------------------------------------------------------
-- Lockdown
-- ---------------------------------------------------------------------------
select ok(
  (select bool_and(relrowsecurity and relforcerowsecurity) from pg_class
   where oid in ('public.colors'::regclass, 'public.duos'::regclass,
                 'public.duo_invites'::regclass, 'public.unlocked_colors'::regclass)),
  'row level security is enabled and forced on colors, duos, duo_invites and unlocked_colors'
);
select ok(
  not has_column_privilege('authenticated', 'public.duo_invites', 'code_hash', 'select'),
  'signed-in users cannot read invite code hashes'
);
select ok(
  not (has_function_privilege('anon', 'public.create_invite()', 'execute')
    or has_function_privilege('anon', 'public.accept_invite(text)', 'execute')
    or has_function_privilege('anon', 'public.create_duo(uuid, text, text)', 'execute')
    or has_function_privilege('anon', 'public.set_background(text)', 'execute')),
  'anonymous users cannot call any duo or color RPC'
);

-- ---------------------------------------------------------------------------
-- create_invite
-- ---------------------------------------------------------------------------
:as_noprofile
select throws_ok($$ select public.create_invite() $$, '42501', 'complete your profile first',
  'someone without a profile cannot create an invite');

:as_kat
select set_config('test.code', (select code from public.create_invite()), true);
select matches(current_setting('test.code'), '^[A-HJ-NP-Z2-9]{10}$',
  'an invite code is 10 characters with no look-alike letters or digits');
select is((select count(*)::int from public.duo_invites), 1, 'the inviter can see their own invite');

:as_owner
select is(
  (select count(*)::int from public.duo_invites where code_hash = extensions.digest(current_setting('test.code'), 'sha256')),
  1,
  'only the SHA-256 hash of the code is stored'
);

:as_maya
select is((select count(*)::int from public.duo_invites), 0, 'a stranger cannot see someone else''s invites');

-- ---------------------------------------------------------------------------
-- accept_invite
-- ---------------------------------------------------------------------------
:as_noprofile
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.code')), '42501', 'complete your profile first',
  'someone without a profile cannot accept an invite');

:as_kat
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.code')), '22023', 'you can''t accept your own invite',
  'a person cannot accept their own invite');

:as_maya
select throws_ok($$ select public.accept_invite('not a code') $$, '22023', 'invite code is invalid',
  'a malformed code is rejected');
select throws_ok($$ select public.accept_invite('ABCDEFGHJK') $$, '22023', 'invite code is invalid',
  'a well-formed code that doesn''t exist is rejected');
select set_config('test.duo', public.accept_invite(lower(current_setting('test.code')))::text, true);
select isnt(current_setting('test.duo'), '', 'a friend can accept an invite, and codes are not case sensitive');

select is(
  (select status::text from public.duos where id = current_setting('test.duo')::uuid),
  'pending',
  'accepting an invite creates a pending duo'
);
select is((select count(*)::int from public.unlocked_colors), 0, 'a pending duo unlocks no color');
select is((select count(*)::int from public.profiles where id = :kat), 1, 'a duo partner can read their friend''s profile');

:as_kat
select is((select count(*)::int from public.duos where id = current_setting('test.duo')::uuid), 1,
  'the inviter can see the pending duo');
select ok((select used_at is not null from public.duo_invites limit 1), 'the inviter sees that the invite was used');

:as_theo
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.code')), '22023', 'invite has already been used',
  'an invite code works only once');
select is((select count(*)::int from public.duos), 0, 'a stranger cannot see other people''s duos');
select is((select count(*)::int from public.profiles where id in (:kat, :maya)), 0,
  'a stranger cannot read duo members'' profiles');

:as_kat
select set_config('test.code2', (select code from public.create_invite()), true);
:as_maya
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.code2')), '22023', 'you two are already a duo',
  'two friends cannot have two live duos together');

-- ---------------------------------------------------------------------------
-- create_duo
-- ---------------------------------------------------------------------------
select throws_ok(format('select public.create_duo(%L, %L, %L)', current_setting('test.duo'), 'Taco Twins', 'pink'),
  '42501', 'only the person who sent the invite can set up the duo',
  'the friend who accepted cannot set up the duo');

:as_sam
select throws_ok(format('select public.create_duo(%L, %L, %L)', current_setting('test.duo'), 'Taco Twins', 'pink'),
  '42501', 'duo not found', 'a stranger cannot set up someone else''s duo');

:as_kat
select throws_ok(format('select public.create_duo(%L, %L, %L)', current_setting('test.duo'), 'Taco Twins', 'cotton_candy'),
  '22023', 'pick one of the six duo colors', 'a mix cannot be picked as a duo color');
select throws_ok(format('select public.create_duo(%L, %L, %L)', current_setting('test.duo'), repeat('x', 41), 'pink'),
  '22023', 'duo name must be 40 characters or fewer', 'a duo name over 40 characters is rejected');
select throws_ok(format('select public.create_duo(%L, %L, %L)', current_setting('test.duo'), 'Taco Twins', 'blue'),
  '22023', 'one of you already has a duo in this color', 'a person cannot have two duos in the same color');

select is(
  (select array[status::text, name, color] from public.create_duo(current_setting('test.duo')::uuid, '  Taco Twins ', 'pink')),
  array['active', 'Taco Twins', 'pink'],
  'the inviter can set up the duo, which becomes active with a trimmed name'
);
select is((select array_agg(color) from public.unlocked_colors), array['pink'],
  'setting up a duo unlocks its color for the inviter');
select throws_ok(format('select public.create_duo(%L, %L, %L)', current_setting('test.duo'), 'Again', 'mint'),
  '22023', 'duo is already set up', 'a duo cannot be set up twice');

:as_maya
select is((select array_agg(color) from public.unlocked_colors), array['pink'],
  'setting up a duo unlocks its color for the friend too');

-- ---------------------------------------------------------------------------
-- set_background
-- ---------------------------------------------------------------------------
select is(public.set_background('pink'), 'pink', 'a person can use an unlocked color as their background');
select is((select background_color from public.profiles where id = :maya), 'pink', 'the background is saved');
select throws_ok($$ select public.set_background('blue') $$, '22023', 'that color isn''t unlocked yet',
  'a locked duo color cannot be the background');
select throws_ok($$ select public.set_background('cotton_candy') $$, '22023', 'that color isn''t unlocked yet',
  'a mix that hasn''t been unlocked cannot be the background');
select throws_ok($$ select public.set_background('rainbow') $$, '22023', 'that color isn''t unlocked yet',
  'an unknown color is rejected');
select is(public.set_background('white'), 'white', 'anyone can switch back to white');

-- ---------------------------------------------------------------------------
-- No direct writes
-- ---------------------------------------------------------------------------
select throws_ok(format('insert into public.duos (member_a, member_b, invited_by) values (%L, %L, %L)', :maya, :sam, :maya),
  '42501', null, 'a person cannot insert a duo directly');
select throws_ok(format('insert into public.unlocked_colors (user_id, color) values (%L, %L)', :maya, 'butter'),
  '42501', null, 'a person cannot unlock a color directly');
select throws_ok($$ update public.colors set name = 'Hacked' $$, '42501', null, 'a person cannot change the color list');

-- ---------------------------------------------------------------------------
-- Invite limits and expiry (rows staged as owner)
-- ---------------------------------------------------------------------------
:as_owner
insert into public.duo_invites (inviter, code_hash)
select :jess, extensions.gen_random_bytes(32) from generate_series(1, 5);
insert into public.duo_invites (inviter, code_hash, created_at, expires_at)
select :theo, extensions.gen_random_bytes(32), now() - interval '2 hours', now() - interval '1 hour'
from generate_series(1, 20);

:as_jess
select throws_ok($$ select public.create_invite() $$, '22023', 'you have too many open invites',
  'a person can have at most 5 open invites');
:as_theo
select throws_ok($$ select public.create_invite() $$, '22023', 'daily invite limit reached',
  'a person can create at most 20 invites a day');

:as_priya
select set_config('test.expired', (select code from public.create_invite()), true);
:as_owner
update public.duo_invites
set created_at = now() - interval '8 days', expires_at = now() - interval '1 day'
where code_hash = extensions.digest(current_setting('test.expired'), 'sha256');
:as_sam
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.expired')), '22023', 'invite has expired',
  'an expired invite cannot be accepted');

-- ---------------------------------------------------------------------------
-- Three-duo limit. Kat has Maya (pink) and Jess (blue); add Priya (mint) as owner.
-- ---------------------------------------------------------------------------
:as_owner
insert into public.duos (member_a, member_b, invited_by, color, status, activated_at)
values (:kat, :priya, :kat, 'mint', 'active', now());

:as_sam
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.code2')), '22023', 'your friend already has 3 duos',
  'an invite cannot be accepted when the inviter already has 3 duos');
:as_kat
select throws_ok($$ select public.create_invite() $$, '22023', 'you already have 3 duos',
  'a person with 3 duos cannot create an invite');
:as_sam
select set_config('test.code3', (select code from public.create_invite()), true);
:as_kat
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.code3')), '22023', 'you already have 3 duos',
  'a person with 3 duos cannot accept an invite');

:as_owner
update public.duos set status = 'dissolved', dissolved_at = now() where member_a = :kat and member_b = :priya;
:as_kat
select lives_ok(format('select public.accept_invite(%L)', current_setting('test.code3')),
  'a dissolved duo frees up a slot');
select is((select count(*)::int from public.unlocked_colors), 1,
  'colors stay unlocked and nothing new unlocks until the new duo is set up');

-- ---------------------------------------------------------------------------
-- Blocks (slice 4): a blocked pair cannot form a duo, and the error doesn't reveal the block.
-- ---------------------------------------------------------------------------
:as_priya
select set_config('test.code_block', (select code from public.create_invite()), true);
:as_owner
insert into public.blocks (blocker, blocked) values (:theo, :priya);
:as_theo
select throws_ok(format('select public.accept_invite(%L)', current_setting('test.code_block')), '22023', 'invite code is invalid',
  'a blocked pair cannot form a duo');

select * from finish();
rollback;
