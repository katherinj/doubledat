-- Slice 11: notifications (DD-TDD-001 sections 7 and 8, DD-UXD-001 D13).
--
-- One table is both the in-app list (D13) and the push outbox. Triggers write it when something happens
-- (a like to veto, a veto, a match, a chat message); nobody inserts directly. The push-dispatch Edge Function
-- claims due rows with the service role, sends them and marks them pushed, so a failed push never blocks a
-- database write. Push and list text is built from names only: never message bodies, orientation or location.

create extension if not exists pg_net with schema extensions;

create type public.notification_kind as enum ('like_to_veto', 'like_vetoed', 'match', 'message');

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind public.notification_kind not null,
  -- My duo it is about.
  duo_id uuid not null references public.duos (id) on delete cascade,
  like_id uuid references public.duo_likes (id) on delete cascade,
  match_id uuid references public.matches (id) on delete cascade,
  -- Names to show, copied when the row is written: the other duo's name and first names, who acted, and for
  -- a match whether its mix is a new color for me. Never message text.
  data jsonb not null default '{}' check (jsonb_typeof(data) = 'object'),
  created_at timestamptz not null default now(),
  read_at timestamptz,
  -- Not pushed before this: quiet hours for likes and vetoes, and the retry backoff.
  send_after timestamptz not null default now(),
  pushed_at timestamptz,
  push_attempts int not null default 0 check (push_attempts between 0 and 3),
  check ((kind in ('like_to_veto', 'like_vetoed')) = (like_id is not null)),
  check ((kind in ('match', 'message')) = (match_id is not null))
);

comment on table public.notifications is
'What happened to me (D13) and the push outbox. Written only by triggers; read by its recipient; pushed by push-dispatch.';

create index notifications_user_created_idx on public.notifications (user_id, created_at desc);
create index notifications_due_idx on public.notifications (send_after) where pushed_at is null and push_attempts < 3;
create index notifications_duo_idx on public.notifications (duo_id);
create index notifications_like_idx on public.notifications (like_id);
create index notifications_match_idx on public.notifications (match_id);
-- created_at is when it happened (the like, veto, match or latest message), not when the row was written.
-- Messages collapse into one waiting push per chat per person.
create unique index notifications_waiting_message_idx on public.notifications (user_id, match_id)
where kind = 'message' and pushed_at is null;

alter table public.notifications enable row level security;
alter table public.notifications force row level security;

revoke all on public.notifications from anon, authenticated;
grant select on public.notifications to authenticated;

create policy notifications_read_own on public.notifications
for select to authenticated
using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- Device tokens (private: Edge Functions and the RPCs below only)
-- ---------------------------------------------------------------------------

create table private.device_tokens (
  token text primary key check (char_length(token) between 1 and 4096),
  user_id uuid not null references public.profiles (id) on delete cascade,
  platform text not null check (platform in ('ios', 'android')),
  -- IANA name, for quiet hours.
  time_zone text not null,
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);

comment on table private.device_tokens is
'Push tokens per device. A token belongs to whoever registered it last; dead tokens are removed by push-dispatch.';

create index device_tokens_user_idx on private.device_tokens (user_id, last_seen_at desc);

alter table private.device_tokens enable row level security;
alter table private.device_tokens force row level security;

-- register_device(token, platform, time_zone): stores this device's push token for me.
create function public.register_device(p_token text, p_platform text, p_time_zone text) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  if p_token is null or char_length(p_token) not between 1 and 4096
    or p_platform is null or p_platform not in ('ios', 'android')
    or p_time_zone is null or not exists (select 1 from pg_catalog.pg_timezone_names where name = p_time_zone)
  then
    raise exception 'invalid device' using errcode = '22023';
  end if;
  perform private.take_rate_limit(v_uid, 'device_registrations', interval '1 day', 50);

  insert into private.device_tokens (token, user_id, platform, time_zone)
  values (p_token, v_uid, p_platform, p_time_zone)
  on conflict (token) do update
  set user_id = excluded.user_id, platform = excluded.platform, time_zone = excluded.time_zone, last_seen_at = now();
end;
$$;

-- unregister_device(token): forgets this device's token for me (sign out).
create function public.unregister_device(p_token text) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  delete from private.device_tokens where token = p_token and user_id = v_uid;
end;
$$;

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- The other duo, as names to show: {"duo_name": ..., "names": [first, first]}.
create function private.duo_label(p_duo uuid) returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object('duo_name', d.name, 'names', jsonb_build_array(pa.first_name, pb.first_name))
  from public.duos as d
  join public.profiles as pa on pa.id = d.member_a
  join public.profiles as pb on pb.id = d.member_b
  where d.id = p_duo;
$$;

create function private.first_name(p_user uuid) returns text
language sql
stable
set search_path = ''
as $$
  select first_name from public.profiles where id = p_user;
$$;

-- When a like or veto push may go out: held from 11 PM to 8 AM in the time zone of the person's most recently
-- used device (UTC if they have none, though then there is nothing to push).
create function private.after_quiet_hours(p_user uuid, p_at timestamptz) returns timestamptz
language plpgsql
stable
set search_path = ''
as $$
declare
  v_zone text;
  v_local timestamp;
begin
  select time_zone into v_zone from private.device_tokens where user_id = p_user order by last_seen_at desc limit 1;
  v_local := p_at at time zone coalesce(v_zone, 'UTC');
  if v_local::time >= time '23:00' then
    return ((v_local::date + 1) + time '08:00') at time zone coalesce(v_zone, 'UTC');
  elsif v_local::time < time '08:00' then
    return (v_local::date + time '08:00') at time zone coalesce(v_zone, 'UTC');
  end if;
  return p_at;
end;
$$;

-- ---------------------------------------------------------------------------
-- Triggers that write notifications
-- ---------------------------------------------------------------------------

-- A new like: my partner may veto it for 24 hours.
create function private.notify_like_insert() returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_partner uuid;
begin
  if new.status <> 'pending_veto' then
    return null;
  end if;
  select case when member_a = new.liked_by then member_b else member_a end into v_partner
  from public.duos where id = new.from_duo;

  insert into public.notifications (user_id, kind, duo_id, like_id, data, created_at, send_after)
  values (
    v_partner, 'like_to_veto', new.from_duo, new.id,
    private.duo_label(new.to_duo) || jsonb_build_object('actor', private.first_name(new.liked_by)),
    new.created_at,
    private.after_quiet_hours(v_partner, now())
  );
  return null;
end;
$$;

create trigger duo_likes_notify_insert
after insert on public.duo_likes
for each row execute function private.notify_like_insert();

-- A like is decided: the veto prompt goes away, and a veto tells the friend who liked.
create function private.notify_like_update() returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_partner uuid;
begin
  if old.status <> 'pending_veto' or new.status = 'pending_veto' then
    return null;
  end if;
  delete from public.notifications where like_id = new.id and kind = 'like_to_veto';

  if new.status = 'vetoed' then
    select case when member_a = new.liked_by then member_b else member_a end into v_partner
    from public.duos where id = new.from_duo;

    insert into public.notifications (user_id, kind, duo_id, like_id, data, created_at, send_after)
    values (
      new.liked_by, 'like_vetoed', new.from_duo, new.id,
      private.duo_label(new.to_duo) || jsonb_build_object('actor', private.first_name(v_partner)),
      coalesce(new.decided_at, now()),
      private.after_quiet_hours(new.liked_by, now())
    );
  end if;
  return null;
end;
$$;

create trigger duo_likes_notify_update
after update of status on public.duo_likes
for each row execute function private.notify_like_update();

-- A match: all four people. Deferred to the end of the transaction so the mix unlock (written right after
-- the match) is visible, and each person learns whether the mix is new to them.
create function private.notify_match_insert() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  insert into public.notifications (user_id, kind, duo_id, match_id, data, created_at)
  select
    p.person,
    'match',
    p.duo,
    new.id,
    private.duo_label(p.other) || jsonb_build_object(
      'mix_color', new.mix_color,
      'new_color', exists (
        select 1 from public.unlocked_colors as u
        where u.user_id = p.person and u.color = new.mix_color and u.source_match = new.id
      )
    ),
    new.created_at
  from public.duos as d
  cross join lateral (
    values (d.member_a, d.id, case when d.id = new.duo_low then new.duo_high else new.duo_low end),
      (d.member_b, d.id, case when d.id = new.duo_low then new.duo_high else new.duo_low end)
  ) as p (person, duo, other)
  where d.id in (new.duo_low, new.duo_high);
  return null;
end;
$$;

create constraint trigger matches_notify_insert
after insert on public.matches
deferrable initially deferred
for each row execute function private.notify_match_insert();

-- An ended match takes its notifications with it: nothing to open any more.
create function private.notify_match_ended() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if old.status = 'active' and new.status = 'ended' then
    delete from public.notifications where match_id = new.id;
  end if;
  return null;
end;
$$;

create trigger matches_notify_ended
after update of status on public.matches
for each row execute function private.notify_match_ended();

-- A chat message: one waiting push per chat for each of the other three people, counting messages.
create function private.notify_message_insert() returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_match public.matches;
begin
  select * into v_match from public.matches where id = new.match_id;

  insert into public.notifications (user_id, kind, duo_id, match_id, data, created_at)
  select
    p.person,
    'message',
    d.id,
    new.match_id,
    private.duo_label(case when d.id = v_match.duo_low then v_match.duo_high else v_match.duo_low end)
    || jsonb_build_object('count', 1),
    new.created_at
  from public.duos as d
  cross join lateral (values (d.member_a), (d.member_b)) as p (person)
  where d.id in (v_match.duo_low, v_match.duo_high) and p.person <> new.sender_id
  on conflict (user_id, match_id) where kind = 'message' and pushed_at is null
  do update set
    data = public.notifications.data || jsonb_build_object('count', (public.notifications.data ->> 'count')::int + 1),
    created_at = excluded.created_at,
    send_after = now(),
    push_attempts = 0;
  return null;
end;
$$;

create trigger messages_notify_insert
after insert on public.messages
for each row execute function private.notify_message_insert();

-- ---------------------------------------------------------------------------
-- For the app
-- ---------------------------------------------------------------------------

-- mark_notifications_read(ids): marks these of my notifications read; null marks all of them.
create function public.mark_notifications_read(p_ids uuid[] default null) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  if p_ids is not null and cardinality(p_ids) > 200 then
    raise exception 'too many notifications' using errcode = '22023';
  end if;
  update public.notifications set read_at = now()
  where user_id = v_uid and read_at is null and (p_ids is null or id = any (p_ids));
end;
$$;

-- ---------------------------------------------------------------------------
-- For push-dispatch (service role only)
-- ---------------------------------------------------------------------------

-- claim_push_batch(limit): the next due notifications with their recipients' device tokens. Each claim counts
-- as an attempt and moves send_after on (1, 5, then 25 minutes), so a send that fails is retried later and
-- given up after 3 attempts. Rows for people with no device are marked pushed: there is nowhere to send them.
create function public.claim_push_batch(p_limit int default 100)
returns table (id uuid, kind public.notification_kind, like_id uuid, match_id uuid, data jsonb, tokens jsonb)
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  if p_limit is null or p_limit not between 1 and 500 then
    raise exception 'invalid limit' using errcode = '22023';
  end if;

  update public.notifications as n set pushed_at = now()
  where n.pushed_at is null and n.push_attempts < 3 and n.send_after <= now()
    and not exists (select 1 from private.device_tokens as t where t.user_id = n.user_id);

  return query
  with due as (
    select n.id from public.notifications as n
    where n.pushed_at is null and n.push_attempts < 3 and n.send_after <= now()
    order by n.send_after
    limit p_limit
    for update skip locked
  ),
  claimed as (
    update public.notifications as n
    set push_attempts = n.push_attempts + 1,
      send_after = now() + interval '1 minute' * power(5, n.push_attempts)
    from due
    where n.id = due.id
    returning n.id, n.user_id, n.kind, n.like_id, n.match_id, n.data
  )
  select c.id, c.kind, c.like_id, c.match_id, c.data,
    coalesce(
      (select jsonb_agg(jsonb_build_object('token', t.token, 'platform', t.platform))
       from private.device_tokens as t where t.user_id = c.user_id),
      '[]'::jsonb
    )
  from claimed as c;
end;
$$;

-- finish_push(sent, dead_tokens): marks sent notifications pushed and forgets tokens FCM said are gone.
create function public.finish_push(p_sent uuid[], p_dead_tokens text[]) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  update public.notifications set pushed_at = now() where id = any (coalesce(p_sent, '{}')) and pushed_at is null;
  delete from private.device_tokens where token = any (coalesce(p_dead_tokens, '{}'));
end;
$$;

revoke all on function public.claim_push_batch(int) from public, anon, authenticated;
revoke all on function public.finish_push(uuid[], text[]) from public, anon, authenticated;
grant execute on function public.claim_push_batch(int) to service_role;
grant execute on function public.finish_push(uuid[], text[]) to service_role;

revoke all on function public.register_device(text, text, text) from public, anon;
revoke all on function public.unregister_device(text) from public, anon;
revoke all on function public.mark_notifications_read(uuid[]) from public, anon;
grant execute on function public.register_device(text, text, text) to authenticated;
grant execute on function public.unregister_device(text) to authenticated;
grant execute on function public.mark_notifications_read(uuid[]) to authenticated;

-- ---------------------------------------------------------------------------
-- Waking push-dispatch
-- ---------------------------------------------------------------------------

-- Calls push-dispatch if there is something due. Its address and shared secret come from Vault
-- ('push_dispatch_url', 'push_dispatch_secret'); without them this does nothing, so a database without push
-- set up (tests, a fresh local stack) just keeps its outbox. pg_net sends after commit and never blocks.
create function private.wake_push_dispatch() returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_url text;
  v_secret text;
begin
  select decrypted_secret into v_url from vault.decrypted_secrets where name = 'push_dispatch_url';
  select decrypted_secret into v_secret from vault.decrypted_secrets where name = 'push_dispatch_secret';
  if v_url is null or v_secret is null then
    return;
  end if;
  if not exists (
    select 1 from public.notifications where pushed_at is null and push_attempts < 3 and send_after <= now()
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

revoke all on function private.wake_push_dispatch() from public;

create function private.wake_push_dispatch_trigger() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  perform private.wake_push_dispatch();
  return null;
end;
$$;

-- Right after something new (a match and message push go straight away), and every minute for held and
-- retried ones.
create trigger notifications_wake_dispatch
after insert on public.notifications
for each statement execute function private.wake_push_dispatch_trigger();

select cron.schedule('wake-push-dispatch', '* * * * *', 'select private.wake_push_dispatch()');

-- Old rows go: pushed message rows after a day (they never show in the list), the rest after 90 days.
create function private.prune_notifications(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_count int;
begin
  delete from public.notifications
  where (kind = 'message' and pushed_at < p_now - interval '1 day')
    or (kind = 'message' and push_attempts >= 3 and created_at < p_now - interval '1 day')
    or created_at < p_now - interval '90 days';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

select cron.schedule('prune-notifications', '23 4 * * *', 'select private.prune_notifications()');

-- ---------------------------------------------------------------------------
-- Account deletion also removes my notifications and devices
-- ---------------------------------------------------------------------------

create or replace function public.request_account_deletion() returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_duo uuid;
begin
  if not private.recently_signed_in() then
    raise exception 'recent sign-in required' using errcode = '42501';
  end if;

  for v_duo in
    select id from public.duos
    where v_uid in (member_a, member_b) and status <> 'dissolved'
    order by id
    for update
  loop
    perform private.dissolve_duo(v_duo, v_uid);
  end loop;

  delete from public.duo_invites where inviter = v_uid and used_at is null;
  delete from public.photos where user_id = v_uid;
  delete from public.notifications where user_id = v_uid;
  delete from private.device_tokens where user_id = v_uid;
  update public.messages set deleted_at = now() where sender_id = v_uid and deleted_at is null;
  delete from private.profile_sensitive where user_id = v_uid;
  update public.profiles set deleted_at = now(), updated_at = now() where id = v_uid;

  delete from auth.sessions where user_id = v_uid;
  update auth.users set banned_until = now() + interval '100 years' where id = v_uid;

  insert into private.account_deletions (user_id) values (v_uid);
  insert into private.audit_log (actor, action, subject) values (v_uid, 'account_deletion_requested', v_uid);
end;
$$;
