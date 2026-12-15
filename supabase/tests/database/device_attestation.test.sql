begin;
create extension if not exists pgtap with schema extensions;

select plan(17);

-- ---------------------------------------------------------------------------
-- Fixtures: Ava passed a device check, Ben didn't, Cy already has a profile from before the check existed.
-- ---------------------------------------------------------------------------
\set ava '''d1000000-0000-0000-0000-000000000001'''
\set ben '''d1000000-0000-0000-0000-000000000002'''
\set cy '''d1000000-0000-0000-0000-000000000003'''
\set as_ava 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"d1000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"d1000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cy 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"d1000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'

insert into auth.users (id, email) values
  (:ava, 'test-ava@example.test'),
  (:ben, 'test-ben@example.test'),
  (:cy, 'test-cy@example.test');
insert into public.profiles (id, first_name) values (:cy, 'Cy');

-- ---------------------------------------------------------------------------
-- Defaults and lockdown
-- ---------------------------------------------------------------------------
select is(private.setting_on('attestation_required'), false, 'attestation is not required until a project turns it on');
select is(private.setting_on('no_such_setting'), false, 'an unknown setting is off');

select is(
  (select relforcerowsecurity from pg_catalog.pg_class where oid = 'private.device_attestations'::regclass),
  true, 'device_attestations forces row level security'
);
select is(
  (select relforcerowsecurity from pg_catalog.pg_class where oid = 'private.settings'::regclass),
  true, 'settings forces row level security'
);

:as_ben
select throws_ok($$ select public.record_attestation(auth.uid(), 'ios', '1:1:ios:a') $$, '42501', null,
  'a signed-in user cannot record their own device check');
select throws_ok($$ select count(*) from private.device_attestations $$, '42501', null,
  'a signed-in user cannot read device checks');
select throws_ok($$ update private.settings set enabled = false $$, '42501', null,
  'a signed-in user cannot change settings');

reset role;
set local role anon;
select throws_ok(
  $$ select public.record_attestation('d1000000-0000-0000-0000-000000000002', 'ios', '1:1:ios:a') $$,
  '42501', null, 'an anonymous caller cannot record a device check'
);

-- ---------------------------------------------------------------------------
-- record_attestation (as attest-device, with the service role)
-- ---------------------------------------------------------------------------
reset role;
set local role service_role;
select lives_ok($$ select public.record_attestation('d1000000-0000-0000-0000-000000000001', 'ios', '1:1:ios:a') $$,
  'the service role records a passed device check');
select lives_ok(
  $$ select public.record_attestation('d1000000-0000-0000-0000-000000000001', 'android', '1:1:android:b') $$,
  'checking again replaces the earlier result'
);
select throws_ok($$ select public.record_attestation('d1000000-0000-0000-0000-000000000001', 'web', 'x') $$,
  '22023', 'invalid attestation', 'only iOS and Android checks are accepted');
select throws_ok($$ select public.record_attestation('d1000000-0000-0000-0000-0000000000ff', 'ios', 'x') $$,
  '42501', 'user not found', 'a check for an unknown account is refused');

reset role;
select is(
  (select platform from private.device_attestations where user_id = :ava), 'android',
  'one row per account holds the latest check'
);

-- ---------------------------------------------------------------------------
-- The gate on complete_profile
-- ---------------------------------------------------------------------------
update private.settings set enabled = true where key = 'attestation_required';

:as_ben
select throws_ok($$ select public.complete_profile('Ben', '1995-04-02') $$, '42501', 'device not verified',
  'while required, an account without a device check cannot create a profile');

:as_ava
select lives_ok($$ select public.complete_profile('Ava', '1996-08-14') $$,
  'while required, an account with a device check creates a profile');

:as_cy
select lives_ok($$ select public.complete_profile('Cy', '1994-01-20') $$,
  'a profile made before the check existed can still be saved');

-- ---------------------------------------------------------------------------
-- Account deletion forgets the check
-- ---------------------------------------------------------------------------
reset role;
update public.profiles set deleted_at = now() where id = :ava;
select is((select count(*)::int from private.device_attestations where user_id = :ava), 0,
  'deleting an account removes its device check');

select * from finish();
rollback;
