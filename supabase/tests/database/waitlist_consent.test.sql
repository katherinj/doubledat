begin;
create extension if not exists pgtap with schema extensions;
select plan(5);

select results_eq(
  $$ select version, privacy_updated_on from private.waitlist_notices where accepted order by version $$,
  $$ values ('2026-12-18'::text, date '2026-12-18'), ('2026-12-19'::text, date '2026-12-19') $$,
  'the current and the December 19 notice accept signups while the website switches, each dated as its version'
);
select is(
  (select accepted from private.waitlist_notices where version = '2026-12-17'),
  false, 'the closed notice remains on record and disabled'
);

delete from vault.secrets where name = 'waitlist_email_key';
select vault.create_secret(repeat('k', 64), 'waitlist_email_key');
set local role service_role;
select throws_ok(
  $$ select public.join_waitlist('notice@example.test', 'NY', null, null, null, null, null,
    true, true, '2026-12-17') $$,
  '22023', 'invalid consent version', 'a stale website cannot enroll subscribers'
);
select lives_ok(
  $$ select public.join_waitlist('notice@example.test', 'NY', null, null, null, null, null,
    true, true, '2026-12-18') $$,
  'the service can submit a signup using the open notice'
);
select lives_ok(
  $$ select public.join_waitlist('notice-19@example.test', 'NY', null, null, null, null, null,
    true, true, '2026-12-19') $$,
  'the service can submit a signup using the December 19 notice'
);
reset role;
select * from finish();
rollback;
