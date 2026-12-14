-- Slice 8: safety. Reports (private, staff only), leave_duo(), one shared way to dissolve a duo, and chat
-- retention that keeps a reported chat until its report is closed (DD-TDD-001 sections 5, 7, 8 and 11: T-09, T-13).

-- ===========================================================================
-- private.reports: written only by public.report(). No API access at all; staff read it with the service role.
-- ===========================================================================
create table private.reports (
  id uuid primary key default gen_random_uuid(),
  reporter uuid references public.profiles (id) on delete set null,
  target_type text not null check (target_type in ('duo', 'person', 'message')),
  target_duo uuid references public.duos (id) on delete set null,
  target_user uuid references public.profiles (id) on delete set null,
  target_message bigint references public.messages (id) on delete set null,
  -- The body as it was when reported, so a review doesn't depend on the message surviving (T-09).
  message_body text,
  -- The chat this report is about, if any. Its messages are kept while the report is open.
  match_id uuid references public.matches (id) on delete set null,
  reason text not null check (reason in ('fake_profile', 'harassment', 'inappropriate', 'safety', 'other')),
  details text check (char_length(details) between 1 and 1000),
  blocked boolean not null default false,
  status text not null default 'open' check (status in ('open', 'reviewing', 'closed')),
  created_at timestamptz not null default now(),
  closed_at timestamptz,
  check ((status = 'closed') = (closed_at is not null)),
  -- Only the columns for the report's own type may be set. They can turn null later: a report outlives a purged
  -- message or a deleted account (message_body keeps the words), so presence is checked by report() instead.
  check (
    (target_type = 'duo' and target_user is null and target_message is null)
    or (target_type = 'person' and target_duo is null and target_message is null)
    or (target_type = 'message' and target_duo is null)
  )
);

comment on table private.reports is
'Reports of a duo, a person or a message. Written by public.report(); read by the safety team only.';

create index reports_reporter_idx on private.reports (reporter);
create index reports_target_duo_idx on private.reports (target_duo);
create index reports_target_user_idx on private.reports (target_user);
create index reports_target_message_idx on private.reports (target_message);
create index reports_open_match_idx on private.reports (match_id) where status <> 'closed';
create index reports_open_created_idx on private.reports (created_at) where status <> 'closed';

alter table private.reports enable row level security;
alter table private.reports force row level security;
revoke all on private.reports from public, anon, authenticated;

-- ===========================================================================
-- Helpers
-- ===========================================================================

-- Can this person see duo `p_duo` at all: it shows in Discover for one of their live duos, or it was ever in a
-- match with one of them? Reports and blocks are only accepted for duos the caller has actually seen.
create function private.duo_known_to(p_uid uuid, p_duo uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1 from public.duos as mine
    where p_uid in (mine.member_a, mine.member_b) and mine.status <> 'dissolved' and mine.id <> p_duo
      and (
        private.duo_visible(mine.id, p_duo)
        or exists (
          select 1 from public.matches as m
          where (m.duo_low, m.duo_high) = (least(mine.id, p_duo), greatest(mine.id, p_duo))
        )
      )
  )
$$;

-- The newest match between one of the caller's live duos and any live duo of `p_user`, if there is one.
create function private.shared_match(p_uid uuid, p_user uuid) returns uuid
language sql
stable
set search_path = ''
as $$
  select m.id
  from public.matches as m
  join public.duos as da on da.id = m.duo_low
  join public.duos as db on db.id = m.duo_high
  where (p_uid in (da.member_a, da.member_b) and p_user in (db.member_a, db.member_b))
     or (p_user in (da.member_a, da.member_b) and p_uid in (db.member_a, db.member_b))
  order by m.created_at desc
  limit 1
$$;

-- Dissolves a duo and cleans up after it: its matches end for everyone and its open likes, either way, expire.
-- Unlocked colors and mixes stay unlocked (DD-UXD-001 section 6.2, rule 3).
create function private.dissolve_duo(p_duo uuid, p_by uuid) returns void
language plpgsql
volatile
set search_path = ''
as $$
begin
  update public.duos set status = 'dissolved', dissolved_at = now()
  where id = p_duo and status <> 'dissolved';

  update public.matches set status = 'ended', ended_at = now(), ended_by = p_by
  where status = 'active' and p_duo in (duo_low, duo_high);

  update public.duo_likes set status = 'expired', decided_at = now()
  where status in ('pending_veto', 'active') and p_duo in (from_duo, to_duo);
end;
$$;

revoke all on function private.duo_known_to(uuid, uuid) from public, anon, authenticated;
revoke all on function private.shared_match(uuid, uuid) from public, anon, authenticated;
revoke all on function private.dissolve_duo(uuid, uuid) from public, anon, authenticated;

-- ===========================================================================
-- leave_duo(duo_id): either member leaves; the duo dissolves for both.
-- ===========================================================================
create function public.leave_duo(p_duo_id uuid) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  perform private.require_my_duo(v_uid, p_duo_id);
  perform private.dissolve_duo(p_duo_id, v_uid);
end;
$$;

comment on function public.leave_duo is
'Either member leaves a duo: it dissolves, its matches end and its open likes expire. Colors stay unlocked.';

-- ===========================================================================
-- block_user(user_id): unchanged, except a shared duo now dissolves through private.dissolve_duo(), so its
-- matches with other duos end too instead of staying open with one person gone.
-- ===========================================================================
create or replace function public.block_user(p_user uuid) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_shared uuid;
begin
  if p_user is null or p_user = v_uid or not exists (select 1 from public.profiles where id = p_user) then
    raise exception 'person not found' using errcode = '22023';
  end if;

  insert into public.blocks (blocker, blocked) values (v_uid, p_user)
  on conflict (blocker, blocked) do nothing;

  update public.matches as m
  set status = 'ended', ended_at = now(), ended_by = v_uid
  where m.status = 'active'
    and exists (
      select 1 from public.duos as da, public.duos as db
      where da.id = m.duo_low and db.id = m.duo_high
        and (
          (v_uid in (da.member_a, da.member_b) and p_user in (db.member_a, db.member_b))
          or (p_user in (da.member_a, da.member_b) and v_uid in (db.member_a, db.member_b))
        )
    );

  select id into v_shared from public.duos
  where member_a = least(v_uid, p_user) and member_b = greatest(v_uid, p_user) and status <> 'dissolved';
  if found then
    perform private.dissolve_duo(v_shared, v_uid);
  end if;
end;
$$;

-- ===========================================================================
-- report(target_type, target_id, reason, details, block): files a report, and blocks the reported people if
-- asked, in one transaction. The reported side is never told (DD-UXD-001 D12).
--   duo:     target_id is a duo you have seen; block = both of its people.
--   person:  target_id is someone in a duo you have seen, or your own duo partner; block = that person.
--   message: target_id is a message in one of your chats, sent by someone else; block = its sender.
-- ===========================================================================
create function public.report(
  p_target_type text, p_target_id text, p_reason text, p_details text default null, p_block boolean default false
) returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_details text := nullif(btrim(p_details), '');
  v_duo public.duos;
  v_user uuid;
  v_message public.messages;
  v_match uuid;
  v_id uuid;
begin
  if p_reason is null or p_reason not in ('fake_profile', 'harassment', 'inappropriate', 'safety', 'other') then
    raise exception 'unknown reason' using errcode = '22023';
  end if;
  if char_length(v_details) > 1000 then
    raise exception 'details must be 1,000 characters or fewer' using errcode = '22023';
  end if;
  if p_target_id is null or p_target_type is null then
    raise exception 'nothing to report' using errcode = '22023';
  end if;

  if p_target_type = 'duo' then
    if p_target_id !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
      raise exception 'duo not found' using errcode = '22023';
    end if;
    select * into v_duo from public.duos where id = p_target_id::uuid;
    if not found or not private.duo_known_to(v_uid, v_duo.id) then
      raise exception 'duo not found' using errcode = '22023';
    end if;
    select m.id into v_match from public.matches as m
    where v_duo.id in (m.duo_low, m.duo_high)
      and exists (
        select 1 from public.duos as mine
        where mine.id in (m.duo_low, m.duo_high) and mine.id <> v_duo.id and v_uid in (mine.member_a, mine.member_b)
      )
    order by m.created_at desc
    limit 1;

  elsif p_target_type = 'person' then
    if p_target_id !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
      raise exception 'person not found' using errcode = '22023';
    end if;
    v_user := p_target_id::uuid;
    if v_user = v_uid or not (
      v_user in (select public.my_connection_ids())
      or exists (
        select 1 from public.duos as d
        where v_user in (d.member_a, d.member_b) and d.status <> 'dissolved' and private.duo_known_to(v_uid, d.id)
      )
    ) then
      raise exception 'person not found' using errcode = '22023';
    end if;
    v_match := private.shared_match(v_uid, v_user);

  elsif p_target_type = 'message' then
    if p_target_id !~ '^[0-9]{1,18}$' then
      raise exception 'message not found' using errcode = '22023';
    end if;
    select msg.* into v_message from public.messages as msg
    where msg.id = p_target_id::bigint
      and msg.deleted_at is null
      and exists (
        select 1 from public.matches as m, public.duos as mine
        where m.id = msg.match_id and mine.id in (m.duo_low, m.duo_high)
          and v_uid in (mine.member_a, mine.member_b) and mine.status <> 'dissolved'
      );
    if not found or v_message.sender_id = v_uid then
      raise exception 'message not found' using errcode = '22023';
    end if;
    v_user := v_message.sender_id;
    v_match := v_message.match_id;

  else
    raise exception 'unknown report type' using errcode = '22023';
  end if;

  begin
    perform private.take_rate_limit(v_uid, 'reports', interval '1 day', 10);
  exception when sqlstate '54000' then
    raise exception 'too many reports today' using errcode = '54000';
  end;

  insert into private.reports (
    reporter, target_type, target_duo, target_user, target_message, message_body, match_id, reason, details, blocked
  ) values (
    v_uid, p_target_type, v_duo.id, v_user, v_message.id, v_message.body, v_match, p_reason, v_details,
    coalesce(p_block, false)
  )
  returning id into v_id;

  if coalesce(p_block, false) then
    if p_target_type = 'duo' then
      perform public.block_user(v_duo.member_a);
      perform public.block_user(v_duo.member_b);
    else
      perform public.block_user(v_user);
    end if;
  end if;

  return v_id;
end;
$$;

comment on function public.report is
'Files a report about a duo, person or message the caller has seen; optionally blocks them. 10 per day.';

revoke all on function public.leave_duo(uuid) from public, anon;
revoke all on function public.report(text, text, text, text, boolean) from public, anon;
grant execute on function public.leave_duo(uuid) to authenticated;
grant execute on function public.report(text, text, text, text, boolean) to authenticated;

-- ===========================================================================
-- Retention: an ended chat is still hard-deleted 30 days later, unless a report about it is open.
-- ===========================================================================
create or replace function private.purge_ended_chats(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_deleted int;
begin
  delete from public.messages as msg
  using public.matches as m
  where m.id = msg.match_id and m.status = 'ended' and m.ended_at <= p_now - interval '30 days'
    and not exists (select 1 from private.reports as r where r.match_id = m.id and r.status <> 'closed');
  get diagnostics v_deleted = row_count;

  delete from public.chat_reads as cr
  using public.matches as m
  where m.id = cr.match_id and m.status = 'ended' and m.ended_at <= p_now - interval '30 days'
    and not exists (select 1 from private.reports as r where r.match_id = m.id and r.status <> 'closed');

  return v_deleted;
end;
$$;
