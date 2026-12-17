begin;
create extension if not exists pgtap with schema extensions;

select no_plan();

delete from private.rate_limits where bucket like 'waitlist%';
delete from vault.secrets where name = 'waitlist_email_key';

\set slot_fn '''public.take_waitlist_slot(text, text, int)'''

select ok(not has_function_privilege(r, f, 'execute'), format('%s cannot run %s', r, f))
from unnest(array['anon', 'authenticated']) as r,
  unnest(array[:slot_fn, 'private.purge_waitlist_networks(timestamptz)']) as f;
select ok(has_function_privilege('service_role', :slot_fn, 'execute'), 'the Edge Function can count requests');

select throws_ok($$ select public.take_waitlist_slot('203.0.113.7', 'try', 2) $$, '55000', null,
  'nothing is counted without the hash key');
select vault.create_secret(repeat('k', 64), 'waitlist_email_key');
select throws_ok($$ select public.take_waitlist_slot('203.0.113.7', 'other', 2) $$, '22023', null, 'refuses other steps');
select throws_ok($$ select public.take_waitlist_slot('203.0.113.7', 'try', 0) $$, '22023', null, 'needs a sensible limit');
select throws_ok($$ select public.take_waitlist_slot('203.0.113.7', 'try', null) $$, '22023', null, 'and not a missing one');

set local role service_role;
select ok(public.take_waitlist_slot('203.0.113.7', 'try', 2), 'the first request is allowed');
select ok(public.take_waitlist_slot('203.0.113.7', 'try', 2), 'and the last one within the limit');
select ok(not public.take_waitlist_slot('203.0.113.7', 'try', 2), 'the next is not');
select ok(public.take_waitlist_slot('203.0.113.7', 'signup', 2), 'signups are counted apart from tries');
select ok(public.take_waitlist_slot('203.0.113.8', 'try', 2), 'other networks are not affected');

select ok(public.take_waitlist_slot('2001:db8:1:2::1', 'try', 1), 'an IPv6 address is counted');
select ok(not public.take_waitlist_slot('2001:db8:1:2:ffff:1:2:3', 'try', 1), 'together with the rest of its /64');
select ok(public.take_waitlist_slot('2001:db8:1:3::1', 'try', 1), 'and apart from the next one');

select ok(public.take_waitlist_slot(null, 'try', 1), 'requests without an address');
select ok(not public.take_waitlist_slot('nonsense', 'try', 1), 'share one limit with unreadable ones');
reset role;

select is_empty($$ select 1 from private.rate_limits as r where bucket like 'waitlist%'
  and (r::text like '%203.0.113%' or r::text like '%2001:db8%') $$, 'no address is stored');

-- Retention, at a fixed time.
delete from private.rate_limits where bucket like 'waitlist%';
insert into private.rate_limits (subject, bucket, window_start, used) values
  ('f2000000-0000-0000-0000-000000000001', 'waitlist_try', '2027-01-01 10:06:00+00', 1),
  ('f2000000-0000-0000-0000-000000000002', 'waitlist_signup', '2027-01-01 10:06:00+00', 1),
  ('f2000000-0000-0000-0000-000000000003', 'waitlist_try', '2027-01-01 11:00:00+00', 1),
  ('f2000000-0000-0000-0000-000000000004', 'reports', '2026-01-01 00:00:00+00', 1);
select is(private.purge_waitlist_networks('2027-01-01 11:07:00+00'), 2, 'counters go once their hour is over');
select results_eq($$ select subject from private.rate_limits where subject::text like 'f2000000%' order by 1 $$,
  $$ values ('f2000000-0000-0000-0000-000000000003'::uuid), ('f2000000-0000-0000-0000-000000000004') $$,
  'the current hour and the app''s own limits stay');
select is((select schedule from cron.job where jobname = 'purge-waitlist-networks'), '7 * * * *', 'every hour');

select * from finish();
rollback;
