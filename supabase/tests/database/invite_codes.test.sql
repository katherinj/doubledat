begin;
create extension if not exists pgtap with schema extensions;

select plan(14);

-- ---------------------------------------------------------------------------
-- Fixtures: Ivy invites; Jo, Lee and Bo accept. Codes are inserted by hash, as create_invite stores them.
-- ---------------------------------------------------------------------------
\set ivy '''c1000000-0000-0000-0000-000000000001'''
\set jo '''c1000000-0000-0000-0000-000000000002'''
\set lee '''c1000000-0000-0000-0000-000000000003'''
\set bo '''c1000000-0000-0000-0000-000000000004'''
\set as_ivy 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c1000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_jo 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c1000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_lee 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c1000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_bo 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"c1000000-0000-0000-0000-000000000004"}'', true); set local role authenticated;'

insert into auth.users (id, email) values
  (:ivy, 'test-ivy@example.test'),
  (:jo, 'test-jo@example.test'),
  (:lee, 'test-lee@example.test'),
  (:bo, 'test-bo@example.test');
insert into public.profiles (id, first_name) values (:ivy, 'Ivy'), (:jo, 'Jo'), (:lee, 'Lee'), (:bo, 'Bo');

-- An expired invite and an open one that share XO482913 (codes repeat once an invite is closed), an invite made
-- before XO codes, and one for Bo, who Ivy has blocked.
insert into public.duo_invites (id, inviter, code_hash, created_at, expires_at) values
  ('c2000000-0000-0000-0000-000000000001', :ivy, extensions.digest('XO482913', 'sha256'),
   now() - interval '10 days', now() - interval '3 days'),
  ('c2000000-0000-0000-0000-000000000002', :ivy, extensions.digest('XO482913', 'sha256'), now(), now() + interval '7 days'),
  ('c2000000-0000-0000-0000-000000000003', :ivy, extensions.digest('K7QM2RX9PA', 'sha256'), now(), now() + interval '7 days'),
  ('c2000000-0000-0000-0000-000000000004', :ivy, extensions.digest('XO111222', 'sha256'), now(), now() + interval '7 days');
insert into public.blocks (blocker, blocked) values (:ivy, :bo);

-- ---------------------------------------------------------------------------
-- Making codes
-- ---------------------------------------------------------------------------
:as_ivy
select matches((select code from public.create_invite()), '^XO[0-9]{6}$', 'create_invite makes XO + 6 digit codes');

reset role;
select hasnt_index('public', 'duo_invites', 'duo_invites_code_hash_key', 'a code need not be unique across old invites');
select has_index('public', 'duo_invites', 'duo_invites_code_hash_idx', 'codes are still looked up by an index');

-- ---------------------------------------------------------------------------
-- Accepting
-- ---------------------------------------------------------------------------
:as_jo
select isnt(public.accept_invite(' xo 482-913 '), null, 'a code typed with spaces, a dash or lower case works');
reset role;
select ok(
  (select used_by = :jo from public.duo_invites where id = 'c2000000-0000-0000-0000-000000000002'),
  'a shared code joins the open invite, not the expired one'
);

:as_lee
select isnt(public.accept_invite('K7QM2RX9PA'), null, 'a code made before XO codes still works until it expires');
select throws_ok($$ select public.accept_invite('XO48291') $$, '22023', 'invite code is invalid',
  'a code with the wrong number of digits is refused');
select throws_ok($$ select public.accept_invite('XO482913') $$, '22023', 'invite has already been used',
  'once the open invite is used, the code says so');

:as_bo
select is(public.accept_invite('XO111222'), null, 'a blocked person gets the same answer as for a wrong code');

-- ---------------------------------------------------------------------------
-- 10 tries an hour. Bo has used 1 above.
-- ---------------------------------------------------------------------------
select is(
  (select count(*)::int from generate_series(1, 8) as n where public.accept_invite('XO00000' || n) is null),
  8,
  'wrong codes join nothing'
);
select is(public.accept_invite('XO000009'), null, 'the 10th try in an hour is still allowed');
select throws_ok($$ select public.accept_invite('XO000010') $$, '54000', null, 'the 11th try in an hour is refused');

reset role;
select is(
  (select used from private.rate_limits where subject = :bo and bucket = 'invite_tries'),
  10,
  'wrong codes are counted, not rolled back'
);
delete from public.blocks where blocker = :ivy and blocked = :bo;
:as_bo
select throws_ok($$ select public.accept_invite('XO111222') $$, '54000', null,
  'after the limit even a right code waits for the next hour');

select * from finish();
rollback;
