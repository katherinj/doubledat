-- The doubledat.co waitlist, part 3: confirmation emails, confirm and leave links, and addresses that bounce
-- (docs/waitlist.md; DD-TDD-001 section 11: T-16, T-17 and T-18).
--
-- Only the waitlist Edge Functions (service role) can run the public functions here.

-- ---------------------------------------------------------------------------
-- private.waitlist_emails: confirmation emails to send, one for each request that join_waitlist acted on.
-- ---------------------------------------------------------------------------
create table private.waitlist_emails (
  id uuid primary key default gen_random_uuid(),
  signup_id uuid not null references private.waitlist_signups (id) on delete cascade,
  answers_version int not null check (answers_version >= 1),
  attempts int not null default 0 check (attempts between 0 and 8),
  next_attempt_at timestamptz not null default now(),
  sent_at timestamptz,
  -- Postmark refused this address for good.
  refused_at timestamptz,
  created_at timestamptz not null default now(),
  unique (signup_id, answers_version),
  check (num_nonnulls(sent_at, refused_at) <= 1)
);

comment on table private.waitlist_emails is
'Outbox of waitlist confirmation emails. Holds no address or link: those are added when an email is sent.';

create index waitlist_emails_due_idx on private.waitlist_emails (next_attempt_at)
where sent_at is null and refused_at is null and attempts < 8;

-- ---------------------------------------------------------------------------
-- private.waitlist_links: the links in those emails. Holds only a SHA-256 hash of each 256-bit token, so nobody who
-- reads this table can use a link. Every attempt to send makes new links; earlier ones keep working.
--   confirm  confirms the answers it was sent for, for 7 days
--   leave    takes the address off the list, for as long as we remember the address
-- ---------------------------------------------------------------------------
create table private.waitlist_links (
  token_hash bytea primary key check (octet_length(token_hash) = 32),
  signup_id uuid not null references private.waitlist_signups (id) on delete cascade,
  purpose text not null check (purpose in ('confirm', 'leave')),
  answers_version int not null check (answers_version >= 1),
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  check ((purpose = 'confirm') = (expires_at is not null))
);

comment on table private.waitlist_links is 'Hashes of the confirm and leave links sent to people on the waitlist.';

create index waitlist_links_signup_idx on private.waitlist_links (signup_id);
-- The hourly limit counts one confirm link for each attempt to send.
create index waitlist_links_hour_idx on private.waitlist_links (created_at) where purpose = 'confirm';

-- ---------------------------------------------------------------------------
-- private.waitlist_webhook_events: Postmark's reports already handled, so a repeat changes nothing.
-- ---------------------------------------------------------------------------
create table private.waitlist_webhook_events (
  id text primary key check (char_length(id) between 1 and 100),
  created_at timestamptz not null default now()
);

comment on table private.waitlist_webhook_events is 'IDs of handled Postmark webhooks. Holds no address.';

create index waitlist_webhook_events_created_idx on private.waitlist_webhook_events (created_at);

alter table private.waitlist_emails enable row level security;
alter table private.waitlist_emails force row level security;
alter table private.waitlist_links enable row level security;
alter table private.waitlist_links force row level security;
alter table private.waitlist_webhook_events enable row level security;
alter table private.waitlist_webhook_events force row level security;
revoke all on private.waitlist_emails, private.waitlist_links, private.waitlist_webhook_events
from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Queueing and waking. join_waitlist records a 'given' consent exactly when an email is wanted.
-- ---------------------------------------------------------------------------
create function private.queue_waitlist_email() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  insert into private.waitlist_emails (signup_id, answers_version) values (new.signup_id, new.answers_version);
  return null;
end;
$$;

-- Calls waitlist-dispatch if an email is waiting. Its address and shared secret come from Vault
-- ('waitlist_dispatch_url', 'waitlist_dispatch_secret'); without them this does nothing and emails wait. pg_net sends
-- after commit, so a failed email can never stop a signup from being saved.
create function private.wake_waitlist_dispatch() returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_url text;
  v_secret text;
begin
  select decrypted_secret into v_url from vault.decrypted_secrets where name = 'waitlist_dispatch_url';
  select decrypted_secret into v_secret from vault.decrypted_secrets where name = 'waitlist_dispatch_secret';
  if v_url is null or v_secret is null then
    return;
  end if;
  if not exists (
    select 1 from private.waitlist_emails
    where sent_at is null and refused_at is null and attempts < 8 and next_attempt_at <= now()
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

create function private.wake_waitlist_dispatch_trigger() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  perform private.wake_waitlist_dispatch();
  return null;
end;
$$;

revoke all on function private.queue_waitlist_email() from public, anon, authenticated;
revoke all on function private.wake_waitlist_dispatch() from public, anon, authenticated;
revoke all on function private.wake_waitlist_dispatch_trigger() from public, anon, authenticated;

create trigger waitlist_consents_queue_email
after insert on private.waitlist_consents
for each row when (new.event = 'given') execute function private.queue_waitlist_email();

create trigger waitlist_emails_wake_dispatch
after insert on private.waitlist_emails
for each statement execute function private.wake_waitlist_dispatch_trigger();

select cron.schedule('wake-waitlist-dispatch', '* * * * *', 'select private.wake_waitlist_dispatch()');

-- ---------------------------------------------------------------------------
-- claim_waitlist_emails(limit): emails to send now, each with new links. At most 500 an hour for the whole project;
-- the rest wait their turn. A claimed email comes back after 2, 10, 50, then 60 minutes unless it is finished, and is
-- given up on after 8 attempts. The tokens are returned here once and never stored.
-- ---------------------------------------------------------------------------
create function public.claim_waitlist_emails(p_limit int default 50)
returns table (id uuid, email text, confirm_token text, leave_token text)
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_left int;
  v_email record;
begin
  if p_limit is null or p_limit not between 1 and 100 then
    raise exception 'invalid limit' using errcode = '22023';
  end if;
  -- One claim at a time, so two can't both use the last of the hourly limit.
  perform pg_advisory_xact_lock(hashtextextended('waitlist_emails', 0));
  select 500 - count(*) into v_left from private.waitlist_links as l
  where l.purpose = 'confirm' and l.created_at > now() - interval '1 hour';

  for v_email in
    select e.id, e.signup_id, e.answers_version, s.email
    from private.waitlist_emails as e
    join private.waitlist_signups as s on s.id = e.signup_id
    where e.sent_at is null and e.refused_at is null and e.attempts < 8 and e.next_attempt_at <= now()
      -- Not if they have confirmed, left, or sent newer answers since.
      and s.status = 'pending' and s.answers_version = e.answers_version
    order by e.next_attempt_at, e.created_at
    limit greatest(0, least(p_limit, v_left))
    for update of e skip locked
  loop
    update private.waitlist_emails as e
    set attempts = e.attempts + 1,
      next_attempt_at = now() + interval '1 minute' * least(60, 2 * power(5, least(e.attempts, 3)))
    where e.id = v_email.id;

    id := v_email.id;
    email := v_email.email;
    confirm_token := encode(extensions.gen_random_bytes(32), 'hex');
    leave_token := encode(extensions.gen_random_bytes(32), 'hex');
    insert into private.waitlist_links (token_hash, signup_id, purpose, answers_version, expires_at) values
      (extensions.digest(confirm_token, 'sha256'), v_email.signup_id, 'confirm', v_email.answers_version,
        now() + interval '7 days'),
      (extensions.digest(leave_token, 'sha256'), v_email.signup_id, 'leave', v_email.answers_version, null);
    return next;
  end loop;
end;
$$;

comment on function public.claim_waitlist_emails is
'For waitlist-dispatch (service role only): confirmation emails to send now, with their links'' tokens.';

-- finish_waitlist_emails(sent, refused): sent emails, and those Postmark will never deliver. Others are retried.
create function public.finish_waitlist_emails(p_sent uuid[], p_refused uuid[]) returns void
language sql
volatile
security definer
set search_path = ''
as $$
  update private.waitlist_emails
  set sent_at = case when id = any (coalesce(p_sent, '{}')) then now() end,
    refused_at = case when id = any (coalesce(p_sent, '{}')) then null else now() end
  where id = any (coalesce(p_sent, '{}') || coalesce(p_refused, '{}')) and sent_at is null and refused_at is null
$$;

-- ---------------------------------------------------------------------------
-- Leaving the list. Erases the address and answers; the keyed hash, dates and consent history stay for 12 months.
-- ---------------------------------------------------------------------------
create function private.erase_waitlist_signup(p_id uuid, p_suppression_reason text default null) returns void
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_signup private.waitlist_signups;
begin
  update private.waitlist_signups as s
  set status = case when p_suppression_reason is null then 'unsubscribed' else 'suppressed' end,
    unsubscribed_at = case when p_suppression_reason is null then now() end,
    suppressed_at = case when p_suppression_reason is not null then now() end,
    suppression_reason = p_suppression_reason,
    email = null,
    state_code = null,
    city_code = null,
    custom_state = null,
    custom_city = null,
    platform = null,
    referral_source = null,
    updated_at = now()
  where s.id = p_id
    -- Someone who left can still become suppressed, but a suppressed address stays suppressed.
    and (s.status in ('pending', 'confirmed') or (s.status = 'unsubscribed' and p_suppression_reason is not null))
  returning * into v_signup;
  if found then
    insert into private.waitlist_consents (signup_id, event, answers_version, notice_version)
    values (v_signup.id, case when p_suppression_reason is null then 'withdrawn' else 'suppressed' end,
      v_signup.answers_version, v_signup.notice_version);
  end if;
end;
$$;

revoke all on function private.erase_waitlist_signup(uuid, text) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- confirm_waitlist and leave_waitlist: what the links do. They take the token's SHA-256 hash in hex, so a working
-- link never reaches the database or its logs. True when the link worked, including when it is used again.
-- ---------------------------------------------------------------------------
create function public.confirm_waitlist(p_token_hash text) returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_link private.waitlist_links;
  v_signup private.waitlist_signups;
begin
  if p_token_hash is null or p_token_hash !~ '^[0-9a-f]{64}$' then
    raise exception 'invalid token' using errcode = '22023';
  end if;
  select * into v_link from private.waitlist_links as l
  where l.token_hash = decode(p_token_hash, 'hex') and l.purpose = 'confirm' and l.expires_at > now();
  if not found then
    return false;
  end if;

  select * into v_signup from private.waitlist_signups as s where s.id = v_link.signup_id for update;
  if not found or v_signup.answers_version <> v_link.answers_version
    or v_signup.status not in ('pending', 'confirmed') then
    return false;
  end if;
  if v_signup.status = 'pending' then
    update private.waitlist_signups as s set status = 'confirmed', confirmed_at = now(), updated_at = now()
    where s.id = v_signup.id;
    insert into private.waitlist_consents (signup_id, event, answers_version, notice_version)
    values (v_signup.id, 'confirmed', v_signup.answers_version, v_signup.notice_version);
  end if;
  return true;
end;
$$;

comment on function public.confirm_waitlist is 'For the waitlist Edge Function (service role only): uses a confirm link.';

create function public.leave_waitlist(p_token_hash text) returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_signup_id uuid;
begin
  if p_token_hash is null or p_token_hash !~ '^[0-9a-f]{64}$' then
    raise exception 'invalid token' using errcode = '22023';
  end if;
  select l.signup_id into v_signup_id from private.waitlist_links as l
  where l.token_hash = decode(p_token_hash, 'hex') and l.purpose = 'leave';
  if not found then
    return false;
  end if;
  perform private.erase_waitlist_signup(v_signup_id);
  return true;
end;
$$;

comment on function public.leave_waitlist is 'For the waitlist Edge Function (service role only): uses a leave link.';

-- ---------------------------------------------------------------------------
-- record_waitlist_event(id, email, kind): what Postmark reported about an address. Kinds: 'hard_bounce',
-- 'spam_complaint' and 'unsubscribed'. Does nothing for an address that isn't on the list or a report already handled.
-- ---------------------------------------------------------------------------
create function public.record_waitlist_event(p_event_id text, p_email text, p_kind text) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_signup_id uuid;
begin
  if p_event_id is null or char_length(p_event_id) not between 1 and 100 then
    raise exception 'invalid event' using errcode = '22023';
  end if;
  if p_email is null or char_length(p_email) > 254 then
    raise exception 'invalid email' using errcode = '22023';
  end if;
  if p_kind is null or p_kind not in ('hard_bounce', 'spam_complaint', 'unsubscribed') then
    raise exception 'invalid kind' using errcode = '22023';
  end if;

  insert into private.waitlist_webhook_events (id) values (p_event_id) on conflict (id) do nothing;
  if not found then
    return;
  end if;
  select s.id into v_signup_id from private.waitlist_signups as s where s.email_key = private.waitlist_email_key(p_email);
  if found then
    perform private.erase_waitlist_signup(v_signup_id, nullif(p_kind, 'unsubscribed'));
  end if;
end;
$$;

comment on function public.record_waitlist_event is
'For waitlist-postmark (service role only): takes an address off the list after a bounce, complaint or opt-out.';

revoke all on function public.claim_waitlist_emails(int) from public, anon, authenticated;
revoke all on function public.finish_waitlist_emails(uuid[], uuid[]) from public, anon, authenticated;
revoke all on function public.confirm_waitlist(text) from public, anon, authenticated;
revoke all on function public.leave_waitlist(text) from public, anon, authenticated;
revoke all on function public.record_waitlist_event(text, text, text) from public, anon, authenticated;
grant execute on function public.claim_waitlist_emails(int) to service_role;
grant execute on function public.finish_waitlist_emails(uuid[], uuid[]) to service_role;
grant execute on function public.confirm_waitlist(text) to service_role;
grant execute on function public.leave_waitlist(text) to service_role;
grant execute on function public.record_waitlist_event(text, text, text) to service_role;

-- Postmark retries a report for under an hour.
select cron.schedule('purge-waitlist-webhook-events', '31 4 * * *',
  $$delete from private.waitlist_webhook_events where created_at <= now() - interval '7 days'$$);
