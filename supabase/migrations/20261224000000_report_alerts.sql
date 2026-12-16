-- Moderation, part 2: email the safety team about new reports (DD-TDD-001 sections 8 and 9: T-13).
--
-- The reports table is its own outbox, like notifications: report-alert claims open reports nobody has been told
-- about, emails them, and marks them done. An email holds a report's id and reason only.

alter table private.reports add column alerted_at timestamptz;
alter table private.reports add column alert_attempts int not null default 0 check (alert_attempts >= 0);
alter table private.reports add column alert_after timestamptz not null default now();

create index reports_alert_due_idx on private.reports (alert_after) where alerted_at is null and status <> 'closed';

-- claim_report_alerts(limit): open reports still to be emailed, under-18 and safety reasons first. Each claim
-- moves alert_after on by 1, 5, 25, then 60 minutes. Unlike a push, an alert is never given up on: it is retried
-- hourly until it is sent or the report is closed.
create function public.claim_report_alerts(p_limit int default 50)
returns table (id uuid, reason text, created_at timestamptz)
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  if p_limit is null or p_limit not between 1 and 100 then
    raise exception 'invalid limit' using errcode = '22023';
  end if;

  return query
  with due as (
    select r.id from private.reports as r
    where r.alerted_at is null and r.status <> 'closed' and r.alert_after <= now()
    order by r.reason in ('underage', 'safety') desc, r.created_at
    limit p_limit
    for update skip locked
  ),
  claimed as (
    update private.reports as r
    set alert_attempts = r.alert_attempts + 1,
      alert_after = now() + interval '1 minute' * least(60, power(5, least(r.alert_attempts, 3)))
    from due
    where r.id = due.id
    returning r.id, r.reason, r.created_at
  )
  select c.id, c.reason, c.created_at from claimed as c
  order by (c.reason = 'underage') desc, (c.reason = 'safety') desc, c.created_at;
end;
$$;

comment on function public.claim_report_alerts is
'For report-alert (service role only): open reports to email about. Returns no names, messages or details.';

create function public.finish_report_alerts(p_ids uuid[]) returns void
language sql
volatile
security definer
set search_path = ''
as $$
  update private.reports set alerted_at = now() where id = any (coalesce(p_ids, '{}')) and alerted_at is null
$$;

revoke all on function public.claim_report_alerts(int) from public, anon, authenticated;
revoke all on function public.finish_report_alerts(uuid[]) from public, anon, authenticated;
grant execute on function public.claim_report_alerts(int) to service_role;
grant execute on function public.finish_report_alerts(uuid[]) to service_role;

-- Calls report-alert if a report is waiting. Its address and shared secret come from Vault ('report_alert_url',
-- 'report_alert_secret'); without them this does nothing and reports wait. pg_net sends after commit, so a
-- failed alert can never stop a report from being saved.
create function private.wake_report_alert() returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_url text;
  v_secret text;
begin
  select decrypted_secret into v_url from vault.decrypted_secrets where name = 'report_alert_url';
  select decrypted_secret into v_secret from vault.decrypted_secrets where name = 'report_alert_secret';
  if v_url is null or v_secret is null then
    return;
  end if;
  if not exists (
    select 1 from private.reports where alerted_at is null and status <> 'closed' and alert_after <= now()
  ) then
    return;
  end if;
  perform net.http_post(
    url := v_url,
    body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-dispatch-secret', v_secret)
  );
end;
$$;

create function private.wake_report_alert_trigger() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  perform private.wake_report_alert();
  return null;
end;
$$;

revoke all on function private.wake_report_alert() from public, anon, authenticated;
revoke all on function private.wake_report_alert_trigger() from public, anon, authenticated;

create trigger reports_wake_alert
after insert on private.reports
for each statement execute function private.wake_report_alert_trigger();

select cron.schedule('wake-report-alert', '* * * * *', 'select private.wake_report_alert()');
