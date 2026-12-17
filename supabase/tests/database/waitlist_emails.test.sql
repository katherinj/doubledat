begin;
create extension if not exists pgtap with schema extensions;

select no_plan();

delete from private.waitlist_signups;
delete from private.waitlist_webhook_events;
delete from vault.secrets where name in ('waitlist_email_key', 'waitlist_dispatch_url', 'waitlist_dispatch_secret');
select vault.create_secret(repeat('k', 64), 'waitlist_email_key');
insert into private.waitlist_notices (version, adult_text, consent_text, privacy_updated_on, accepted)
values ('2000-01-01', 'Test age text', 'Test consent text', '2000-01-01', true);

create function pg_temp.sign_up(p_email text, p_state text default 'NY') returns void
language sql
as $$ select public.join_waitlist(p_email, p_state, null, null, null, null, null, true, true, '2000-01-01') $$;
create function pg_temp.saved(p_email text) returns setof private.waitlist_signups
language sql
as $$ select * from private.waitlist_signups where email_key = private.waitlist_email_key(p_email) $$;
-- As the Edge Function does it: the token itself never goes to the database.
create function pg_temp.hash(p_token text) returns text
language sql
as $$ select encode(extensions.digest(p_token, 'sha256'), 'hex') $$;
-- Every email claimed in this test, as a person's inbox would hold it.
create temporary table inbox (n int generated always as identity, id uuid, email text, confirm_token text, leave_token text);
create function pg_temp.deliver(p_limit int default 50) returns int
language plpgsql
as $$
declare v_count int;
begin
  insert into inbox (id, email, confirm_token, leave_token) select * from public.claim_waitlist_emails(p_limit);
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;
-- The newest or first link someone got.
create function pg_temp.link(p_email text, p_kind text, p_first boolean default false) returns text
language sql
as $$
  select pg_temp.hash(case p_kind when 'confirm' then confirm_token else leave_token end) from inbox where email = p_email
  order by case when p_first then n else -n end limit 1
$$;

-- ---------------------------------------------------------------------------
-- Access
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = t::regclass),
  t || ' has row level security enabled and forced')
from unnest(array['private.waitlist_emails', 'private.waitlist_links', 'private.waitlist_webhook_events']) as t;
select ok(not has_table_privilege(r, t, 'select,insert,update,delete,truncate'), format('%s cannot touch %s', r, t))
from unnest(array['anon', 'authenticated', 'service_role']) as r,
  unnest(array['private.waitlist_emails', 'private.waitlist_links', 'private.waitlist_webhook_events']) as t;
create temporary table fns (f text, private boolean);
insert into fns values
  ('public.claim_waitlist_emails(int)', false), ('public.finish_waitlist_emails(uuid[], uuid[])', false),
  ('public.confirm_waitlist(text)', false), ('public.leave_waitlist(text)', false),
  ('public.record_waitlist_event(text, text, text)', false), ('private.erase_waitlist_signup(uuid, text)', true),
  ('private.wake_waitlist_dispatch()', true);
select ok(not has_function_privilege(r, f, 'execute'), format('%s cannot run %s', r, f))
from unnest(array['anon', 'authenticated']) as r, fns;
select is(has_function_privilege('service_role', f, 'execute'), not private, 'service_role: ' || f) from fns;

-- ---------------------------------------------------------------------------
-- Waking the function
-- ---------------------------------------------------------------------------
create temporary table calls_before as select count(*)::int as n from net.http_request_queue;
select pg_temp.sign_up('ana@example.test');
select is((select count(*)::int from net.http_request_queue), (select n from calls_before),
  'a signup is saved, and nothing is called, before sending is set up');
select vault.create_secret('http://localhost/waitlist-dispatch', 'waitlist_dispatch_url');
select vault.create_secret('test-secret', 'waitlist_dispatch_secret');
select pg_temp.sign_up('ben@example.test');
select is((select headers ->> 'x-dispatch-secret' from net.http_request_queue order by id desc limit 1), 'test-secret',
  'then a signup wakes waitlist-dispatch with the shared secret');
select is((select convert_from(body, 'utf8') from net.http_request_queue order by id desc limit 1), '{}',
  'and nothing about the person');
select is((select count(*)::int from net.http_request_queue), (select n + 1 from calls_before), 'once');

-- ---------------------------------------------------------------------------
-- Sending
-- ---------------------------------------------------------------------------
select throws_ok('select * from public.claim_waitlist_emails(0)', '22023', null, 'a claim needs a sensible limit');
select is(pg_temp.deliver(), 2, 'each signup gets one email');
select is(pg_temp.deliver(), 0, 'which is not claimed again at once');
select ok((select bool_and(confirm_token ~ '^[0-9a-f]{64}$' and leave_token ~ '^[0-9a-f]{64}$'
  and confirm_token <> leave_token) from inbox), 'with two different long random links');
select is_empty($$ select 1 from private.waitlist_links as l, inbox as i
  where l::text like '%' || i.confirm_token || '%' or l::text like '%' || i.leave_token || '%' $$, 'that are not stored');
select is_empty($$ select 1 from private.waitlist_emails as e where e::text like '%example.test%' $$,
  'nor is the address, in the queue');

create temporary table waits as select 0 as attempt, interval '0' as wait;
do $$
begin
  for n in 2..9 loop
    insert into waits select e.attempts, e.next_attempt_at - now() from private.waitlist_emails as e
    join pg_temp.saved('ana@example.test') as s on s.id = e.signup_id;
    update private.waitlist_emails set next_attempt_at = now();
    perform pg_temp.deliver();
  end loop;
end;
$$;
select results_eq('select attempt, wait from waits where attempt > 0 order by attempt',
  $$ values (1, interval '2 minutes'), (2, interval '10 minutes'), (3, interval '50 minutes'), (4, interval '1 hour'),
    (5, interval '1 hour'), (6, interval '1 hour'), (7, interval '1 hour'), (8, interval '1 hour') $$,
  'an unfinished email is retried more and more slowly');
select is((select count(*)::int from inbox where email = 'ana@example.test'), 8, 'and 8 times at most');

select pg_temp.sign_up('cleo@example.test');
select pg_temp.sign_up('dev@example.test');
select is(pg_temp.deliver(1), 1, 'a claim takes no more than asked');
select is(pg_temp.deliver(), 1, 'and leaves the rest for the next');
select public.finish_waitlist_emails(
  (select array_agg(id) from inbox where email = 'cleo@example.test'), (select array_agg(id) from inbox where email = 'dev@example.test'));
update private.waitlist_emails set next_attempt_at = now() where attempts < 8;
select is(pg_temp.deliver(), 0, 'sent and refused emails are not sent again');
select lives_ok('select public.finish_waitlist_emails(null, null)', 'finishing nothing is fine');

-- ---------------------------------------------------------------------------
-- Confirming
-- ---------------------------------------------------------------------------
select throws_ok(format('select public.confirm_waitlist(%L)', t), '22023', null, format('refuses the token %L', left(t, 8)))
from unnest(array[null, '', 'nope', repeat('G', 64)]) as t;
select is(public.confirm_waitlist(repeat('0', 64)), false, 'an unknown link does nothing');
select is(public.confirm_waitlist(pg_temp.link('ana@example.test', 'leave')), false, 'a leave link cannot confirm');
select is((select status from pg_temp.saved('ana@example.test')), 'pending', 'so they are still unconfirmed');

select is(public.confirm_waitlist(pg_temp.link('ana@example.test', 'confirm', true)), true,
  'any of the links for the same answers works, even the first');
select results_eq($$ select status, confirmed_at from pg_temp.saved('ana@example.test') $$,
  $$ values ('confirmed', now()) $$, 'and confirms the signup');
select is(public.confirm_waitlist(pg_temp.link('ana@example.test', 'confirm')), true, 'using a link again is fine');
select is((select count(*)::int from private.waitlist_consents as c join pg_temp.saved('ana@example.test') as s
  on s.id = c.signup_id where c.event = 'confirmed'), 1, 'but is recorded once');

-- New answers need a new link.
update private.waitlist_signups set requested_at = now() - interval '10 minutes' where email = 'ben@example.test';
select pg_temp.sign_up('ben@example.test', 'NJ');
select is(public.confirm_waitlist(pg_temp.link('ben@example.test', 'confirm')), false,
  'a link cannot confirm answers it was not sent for');
select is(pg_temp.deliver(), 1, 'the new answers get their own email');
select is(public.confirm_waitlist(pg_temp.link('ben@example.test', 'confirm')), true, 'whose link works');

select results_eq($$ select distinct purpose, expires_at - created_at from private.waitlist_links order by 1 $$,
  $$ values ('confirm', interval '7 days'), ('leave', null) $$, 'a confirm link lasts 7 days');
update private.waitlist_links set expires_at = now() + interval '1 second'
where token_hash = decode(pg_temp.link('cleo@example.test', 'confirm'), 'hex');
update private.waitlist_links set expires_at = now()
where token_hash = decode(pg_temp.link('dev@example.test', 'confirm'), 'hex');
select is(public.confirm_waitlist(pg_temp.link('cleo@example.test', 'confirm')), true, 'it works until the last second');
select is(public.confirm_waitlist(pg_temp.link('dev@example.test', 'confirm')), false, 'and not after');

-- ---------------------------------------------------------------------------
-- Leaving
-- ---------------------------------------------------------------------------
select throws_ok($$ select public.leave_waitlist('nope') $$, '22023', null, 'refuses a malformed token');
select is(public.leave_waitlist(repeat('0', 64)), false, 'an unknown link does nothing');
select is(public.leave_waitlist(pg_temp.link('ana@example.test', 'confirm')), false, 'a confirm link cannot leave');
select is(public.leave_waitlist(pg_temp.link('ana@example.test', 'leave', true)), true, 'a leave link works');
select results_eq(
  $$ select status, email, state_code, unsubscribed_at from pg_temp.saved('ana@example.test') $$,
  $$ values ('unsubscribed', null::text, null::text, now()) $$, 'and erases the address and answers');
select is(public.leave_waitlist(pg_temp.link('ana@example.test', 'leave')), true, 'using it again is fine');
select is((select count(*)::int from private.waitlist_consents as c join pg_temp.saved('ana@example.test') as s
  on s.id = c.signup_id where c.event = 'withdrawn'), 1, 'but is recorded once');
select is(public.confirm_waitlist(pg_temp.link('ana@example.test', 'confirm')), false, 'an old confirm link cannot undo it');

select pg_temp.sign_up('ana@example.test');
select is(public.confirm_waitlist(pg_temp.link('ana@example.test', 'confirm')), false, 'nor confirm a later signup');
select public.leave_waitlist(pg_temp.link('dev@example.test', 'leave'));
select is((select status from pg_temp.saved('dev@example.test')), 'unsubscribed', 'someone who never confirmed can leave too');
select pg_temp.sign_up('eli@example.test');
select public.record_waitlist_event('early', 'eli@example.test', 'unsubscribed');
select is(pg_temp.deliver(), 1, 'nobody is emailed after they leave');
select is((select email from inbox order by n desc limit 1), 'ana@example.test', 'only someone who came back');

-- ---------------------------------------------------------------------------
-- Postmark's reports
-- ---------------------------------------------------------------------------
select throws_ok(format('select public.record_waitlist_event(%L, %L, %L)', i, e, k), '22023', null,
  format('refuses the report %L, %L, %L', left(i, 5), left(e, 5), k))
from (values (null, 'a@b.co', 'hard_bounce'), ('', 'a@b.co', 'hard_bounce'), (repeat('x', 101), 'a@b.co', 'hard_bounce'),
  ('e', null, 'hard_bounce'), ('e', repeat('a', 255), 'hard_bounce'), ('e', 'a@b.co', 'soft_bounce'), ('e', 'a@b.co', null)
) as v (i, e, k);

select public.record_waitlist_event('event-1', 'BEN@example.test', 'hard_bounce');
select results_eq($$ select status, suppression_reason, email from pg_temp.saved('ben@example.test') $$,
  $$ values ('suppressed', 'hard_bounce', null::text) $$, 'an address that bounces for good is erased and blocked');
select is(public.leave_waitlist(pg_temp.link('ben@example.test', 'leave')), true, 'its leave link still answers');
select is((select status from pg_temp.saved('ben@example.test')), 'suppressed', 'but does not unblock it');

select public.record_waitlist_event('event-2', 'cleo@example.test', 'unsubscribed');
select is((select status from pg_temp.saved('cleo@example.test')), 'unsubscribed', 'opting out at Postmark leaves the list');
select pg_temp.sign_up('cleo@example.test');
select public.record_waitlist_event('event-2', 'cleo@example.test', 'unsubscribed');
select is((select status from pg_temp.saved('cleo@example.test')), 'pending', 'a repeated report changes nothing');
select public.record_waitlist_event('event-3', 'cleo@example.test', 'unsubscribed');
select public.record_waitlist_event('event-4', 'cleo@example.test', 'spam_complaint');
select results_eq($$ select status, unsubscribed_at from pg_temp.saved('cleo@example.test') $$,
  $$ values ('suppressed', null::timestamptz) $$, 'a spam complaint blocks even someone who already left');
select lives_ok($$ select public.record_waitlist_event('event-5', 'stranger@example.test', 'spam_complaint') $$,
  'a report about someone else is fine');
select is_empty($$ select 1 from pg_temp.saved('stranger@example.test') $$, 'and adds nobody');
select is_empty($$ select 1 from private.waitlist_webhook_events as e where e::text like '%example.test%' $$,
  'handled reports hold no address');

-- ---------------------------------------------------------------------------
-- The hourly limit
-- ---------------------------------------------------------------------------
delete from private.waitlist_signups;
select pg_temp.sign_up(format('person%s@example.test', n)) from generate_series(1, 3) as n;
insert into private.waitlist_links (token_hash, signup_id, purpose, answers_version, expires_at, created_at)
select extensions.digest('old' || n, 'sha256'), (select id from pg_temp.saved('person1@example.test')), 'confirm', 1, now(),
  now() - case when n <= 498 then interval '59 minutes' else interval '1 hour' end
from generate_series(1, 600) as n;
select is(pg_temp.deliver(), 2, 'at most 500 emails go out in an hour');
select is(pg_temp.deliver(), 0, 'the rest wait');
update private.waitlist_links set created_at = now() - interval '1 hour';
select is(pg_temp.deliver(), 1, 'and go out when the hour is over');

select results_eq($$ select jobname, schedule from cron.job where jobname in ('wake-waitlist-dispatch', 'purge-waitlist-webhook-events') order by 1 $$,
  $$ values ('purge-waitlist-webhook-events', '31 4 * * *'), ('wake-waitlist-dispatch', '* * * * *') $$,
  'waiting emails are checked every minute and handled reports purged daily');

select * from finish();
rollback;
