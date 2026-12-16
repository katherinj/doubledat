begin;
create extension if not exists pgtap with schema extensions;

select plan(19);

-- Keep the local seed's reports and any local wiring out of these tests.
update private.reports set status = 'closed', closed_at = now() where status <> 'closed';
delete from vault.secrets where name in ('report_alert_url', 'report_alert_secret');

\set r_other '''f1000000-0000-0000-0000-000000000001'''
\set r_safety '''f1000000-0000-0000-0000-000000000002'''
\set r_underage '''f1000000-0000-0000-0000-000000000003'''

-- ---------------------------------------------------------------------------
-- Locks
-- ---------------------------------------------------------------------------
select ok(not has_function_privilege(r, f, 'execute'), format('%s cannot run %s', r, f))
from unnest(array['anon', 'authenticated']) as r,
  unnest(array['public.claim_report_alerts(int)', 'public.finish_report_alerts(uuid[])']) as f;
select ok(has_function_privilege('service_role', 'public.claim_report_alerts(int)', 'execute'), 'report-alert can claim');

-- ---------------------------------------------------------------------------
-- Waking the function
-- ---------------------------------------------------------------------------
create temporary table calls_before as select count(*)::int as n from net.http_request_queue;
insert into private.reports (id, target_type, reason, details, created_at) values
  (:r_other, 'duo', 'other', 'private words', now() - interval '3 hours');
select is((select count(*)::int from net.http_request_queue), (select n from calls_before),
  'a report is saved, and nothing is called, before alerts are set up');

select vault.create_secret('http://localhost/report-alert', 'report_alert_url');
select vault.create_secret('test-secret', 'report_alert_secret');
insert into private.reports (id, target_type, reason, created_at) values
  (:r_safety, 'duo', 'safety', now() - interval '2 hours'),
  (:r_underage, 'duo', 'underage', now() - interval '1 hour');
select is((select count(*)::int from net.http_request_queue), (select n + 1 from calls_before),
  'a new report wakes report-alert straight away');
select is((select headers ->> 'x-dispatch-secret' from net.http_request_queue order by id desc limit 1), 'test-secret',
  'with the shared secret');
select is((select convert_from(body, 'utf8') from net.http_request_queue order by id desc limit 1), '{}',
  'and nothing about the report');

-- ---------------------------------------------------------------------------
-- Claiming
-- ---------------------------------------------------------------------------
select throws_ok('select * from public.claim_report_alerts(0)', '22023', null, 'a claim needs a sensible limit');
select results_eq('select id, reason from public.claim_report_alerts()',
  format('values (%L::uuid, ''underage''), (%L::uuid, ''safety''), (%L::uuid, ''other'')', :r_underage, :r_safety, :r_other),
  'every waiting report is claimed, the most urgent first');
select is_empty('select * from public.claim_report_alerts()', 'a claimed report is not claimed again at once');
select is((select alert_after from private.reports where id = :r_other), now() + interval '1 minute', 'it is retried after a minute');

update private.reports set alert_after = now(), alert_attempts = 50 where id = :r_other;
select is((select count(*)::int from public.claim_report_alerts()), 1, 'after many failures it is still retried');
select is((select alert_after from private.reports where id = :r_other), now() + interval '60 minutes', 'every hour');

-- ---------------------------------------------------------------------------
-- Finishing
-- ---------------------------------------------------------------------------
select lives_ok(format('select public.finish_report_alerts(array[%L]::uuid[])', :r_underage), 'a sent alert is marked');
update private.reports set alert_after = now() where status <> 'closed';
select results_eq('select id from public.claim_report_alerts()',
  format('values (%L::uuid), (%L::uuid)', :r_safety, :r_other), 'and never sent again');

update private.reports set alert_after = now() where status <> 'closed';
select private.close_report(:r_safety, 'dismissed');
select results_eq('select id from public.claim_report_alerts()', format('values (%L::uuid)', :r_other),
  'a report closed before its alert went out is not sent');

select public.finish_report_alerts(array[:r_other]::uuid[]);
select private.wake_report_alert();
select is((select count(*)::int from net.http_request_queue), (select n + 1 from calls_before),
  'with nothing waiting, nothing is called');

select * from finish();
rollback;
