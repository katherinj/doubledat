-- Slice 4: blocks, discover, likes with a 24-hour veto, passes, matches and mixed color unlocks.
-- See docs/DD-TDD-001 sections 5, 6 ("Like, veto, match", "Showing only compatible duos",
-- "Unlocking a mixed color on a match"), 7 and 10 ("Abuse controls").
-- Not in this slice: distance filter (no max-distance setting yet), approved-photo filter (no photos yet),
-- push notifications (outbox arrives with chat).

create extension if not exists pg_cron with schema pg_catalog;

-- ===========================================================================
-- public.blocks: a block hides two people from each other across every duo either is in.
-- ===========================================================================
create table public.blocks (
  blocker uuid not null references public.profiles (id) on delete cascade,
  blocked uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker, blocked),
  check (blocker <> blocked)
);

create index blocks_blocked_idx on public.blocks (blocked);

alter table public.blocks enable row level security;
alter table public.blocks force row level security;

-- You see who you blocked; nobody can see who blocked them.
create policy blocks_read_blocker on public.blocks
for select to authenticated
using (blocker = (select auth.uid()));

revoke all on public.blocks from anon, authenticated;
grant select on public.blocks to authenticated;

-- ===========================================================================
-- public.duo_likes
-- ===========================================================================
create type public.like_status as enum ('pending_veto', 'active', 'vetoed', 'expired');

create table public.duo_likes (
  id uuid primary key default gen_random_uuid(),
  from_duo uuid not null references public.duos (id) on delete cascade,
  to_duo uuid not null references public.duos (id) on delete cascade,
  liked_by uuid not null references public.profiles (id) on delete cascade,
  status public.like_status not null default 'pending_veto',
  veto_deadline timestamptz not null default now() + interval '24 hours',
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  unique (from_duo, to_duo),
  check (from_duo <> to_duo),
  check (veto_deadline > created_at)
);

comment on table public.duo_likes is
'A duo''s like of another duo. Pending for 24 hours so the other member can veto; written only by RPCs.';

create index duo_likes_to_duo_idx on public.duo_likes (to_duo);
create index duo_likes_liked_by_idx on public.duo_likes (liked_by);
create index duo_likes_pending_deadline_idx on public.duo_likes (veto_deadline) where status = 'pending_veto';
create index duo_likes_active_created_idx on public.duo_likes (created_at) where status = 'active';

alter table public.duo_likes enable row level security;
alter table public.duo_likes force row level security;

-- Members of the liking duo see its likes (the veto inbox). Vetoes are never shown (DD-UXD-001 flow notes),
-- and the liked duo never sees likes: it only learns about a match.
create policy duo_likes_read_from_duo on public.duo_likes
for select to authenticated
using (status <> 'vetoed' and from_duo in (select public.my_duo_ids()));

revoke all on public.duo_likes from anon, authenticated;
grant select on public.duo_likes to authenticated;

-- ===========================================================================
-- public.passes: hides a duo from Discover for 90 days. Never readable from the API.
-- ===========================================================================
create table public.passes (
  from_duo uuid not null references public.duos (id) on delete cascade,
  to_duo uuid not null references public.duos (id) on delete cascade,
  passed_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (from_duo, to_duo),
  check (from_duo <> to_duo)
);

create index passes_to_duo_idx on public.passes (to_duo);
create index passes_passed_by_idx on public.passes (passed_by);

alter table public.passes enable row level security;
alter table public.passes force row level security;

revoke all on public.passes from anon, authenticated;

-- ===========================================================================
-- public.matches
-- ===========================================================================
create table public.matches (
  id uuid primary key default gen_random_uuid(),
  duo_low uuid not null references public.duos (id),
  duo_high uuid not null references public.duos (id),
  -- The chat color: the named mix of the two duo colors, or the shared duo color if both match.
  mix_color text not null references public.colors (key) check (mix_color <> 'white'),
  status text not null default 'active' check (status in ('active', 'ended')),
  created_at timestamptz not null default now(),
  ended_at timestamptz,
  ended_by uuid references public.profiles (id) on delete set null,
  check (duo_low < duo_high),
  check ((status = 'ended') = (ended_at is not null)),
  -- One match per pair of duos, ever: likes are one per pair too, so an ended match can't restart.
  unique (duo_low, duo_high)
);

comment on table public.matches is
'Two duos that liked each other. Created only by private.try_match(); ended by unmatch() or block_user().';

create index matches_duo_high_idx on public.matches (duo_high);
create index matches_mix_color_idx on public.matches (mix_color);
create index matches_ended_by_idx on public.matches (ended_by);

alter table public.matches enable row level security;
alter table public.matches force row level security;

create policy matches_read_members on public.matches
for select to authenticated
using (duo_low in (select public.my_duo_ids()) or duo_high in (select public.my_duo_ids()));

revoke all on public.matches from anon, authenticated;
grant select on public.matches to authenticated;

-- ===========================================================================
-- unlocked_colors.source_match: which match unlocked a mix (nullable; existing rows stay null).
-- ===========================================================================
alter table public.unlocked_colors
add column source_match uuid references public.matches (id) on delete set null;
create index unlocked_colors_source_match_idx on public.unlocked_colors (source_match);

-- ===========================================================================
-- private.rate_limits: fixed-window counters, written only by private.take_rate_limit().
-- ===========================================================================
create table private.rate_limits (
  subject uuid not null,
  bucket text not null check (bucket ~ '^[a-z_]{1,40}$'),
  window_start timestamptz not null,
  used int not null default 0 check (used >= 0),
  primary key (subject, bucket, window_start)
);

alter table private.rate_limits enable row level security;
alter table private.rate_limits force row level security;
revoke all on private.rate_limits from public, anon, authenticated;

-- Returns how many of p_wanted fit in the current window and records them. Raises 54000 when none fit.
create function private.take_rate_limit(
  p_subject uuid, p_bucket text, p_window interval, p_max int, p_wanted int default 1
) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_window timestamptz := to_timestamp(
    floor(extract(epoch from now()) / extract(epoch from p_window)) * extract(epoch from p_window)
  );
  v_used int;
  v_take int;
begin
  insert into private.rate_limits (subject, bucket, window_start)
  values (p_subject, p_bucket, v_window)
  on conflict (subject, bucket, window_start) do nothing;

  select used into v_used from private.rate_limits
  where subject = p_subject and bucket = p_bucket and window_start = v_window
  for update;

  v_take := least(p_wanted, p_max - v_used);
  if v_take <= 0 then
    raise exception 'daily limit reached' using errcode = '54000';
  end if;

  update private.rate_limits set used = used + v_take
  where subject = p_subject and bucket = p_bucket and window_start = v_window;
  return v_take;
end;
$$;

-- How much is left in the current window, without using any of it.
create function private.rate_limit_remaining(p_subject uuid, p_bucket text, p_window interval, p_max int)
returns int
language sql
stable
set search_path = ''
as $$
  select p_max - coalesce((
    select r.used from private.rate_limits as r
    where r.subject = p_subject and r.bucket = p_bucket
      and r.window_start = to_timestamp(
        floor(extract(epoch from now()) / extract(epoch from p_window)) * extract(epoch from p_window)
      )
  ), 0)
$$;

revoke all on function private.take_rate_limit(uuid, text, interval, int, int) from public, anon, authenticated;
revoke all on function private.rate_limit_remaining(uuid, text, interval, int) from public, anon, authenticated;

-- ===========================================================================
-- Compatibility (DD-TDD-001 6, "Showing only compatible duos").
-- ===========================================================================
create function private.age_of(p_user uuid) returns int
language sql
stable
set search_path = ''
as $$
  select date_part('year', age(current_date, s.birthdate))::int
  from private.profile_sensitive as s
  where s.user_id = p_user
$$;

-- Two people are compatible if each dates the other's gender and is in the other's age range.
create function private.compatible(x uuid, y uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce((
    select px.interested_in && py.gender_identity
      and py.interested_in && px.gender_identity
      and private.age_of(y) between px.age_min and px.age_max
      and private.age_of(x) between py.age_min and py.age_max
    from public.profiles as px
    join public.profiles as py on py.id = y
    where px.id = x
  ), false)
$$;

-- Duos A(a1, a2) and B(b1, b2) work if either pairing is compatible; duos that both allow group hangs skip it.
create function private.duos_compatible(a uuid, b uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce((
    select (da.group_hang_ok and db.group_hang_ok)
      or (private.compatible(da.member_a, db.member_a) and private.compatible(da.member_b, db.member_b))
      or (private.compatible(da.member_a, db.member_b) and private.compatible(da.member_b, db.member_a))
    from public.duos as da, public.duos as db
    where da.id = a and db.id = b
  ), false)
$$;

-- True if anyone in duo a has blocked anyone in duo b, or the other way round.
create function private.duos_blocked(a uuid, b uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1
    from public.duos as da, public.duos as db, public.blocks as bl
    where da.id = a and db.id = b
      and (
        (bl.blocker in (da.member_a, da.member_b) and bl.blocked in (db.member_a, db.member_b))
        or (bl.blocker in (db.member_a, db.member_b) and bl.blocked in (da.member_a, da.member_b))
      )
  )
$$;

-- Can duo `mine` see and like duo `other`? Both active, no shared person, nobody deleted, no blocks, compatible.
create function private.duo_visible(mine uuid, other uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce((
    select dm.status = 'active' and do_.status = 'active'
      and dm.id <> do_.id
      and do_.member_a not in (dm.member_a, dm.member_b)
      and do_.member_b not in (dm.member_a, dm.member_b)
      and not exists (
        select 1 from public.profiles as p
        where p.id in (dm.member_a, dm.member_b, do_.member_a, do_.member_b) and p.deleted_at is not null
      )
      and not private.duos_blocked(dm.id, do_.id)
      and private.duos_compatible(dm.id, do_.id)
    from public.duos as dm, public.duos as do_
    where dm.id = mine and do_.id = other
  ), false)
$$;

revoke all on function private.age_of(uuid) from public, anon, authenticated;
revoke all on function private.compatible(uuid, uuid) from public, anon, authenticated;
revoke all on function private.duos_compatible(uuid, uuid) from public, anon, authenticated;
revoke all on function private.duos_blocked(uuid, uuid) from public, anon, authenticated;
revoke all on function private.duo_visible(uuid, uuid) from public, anon, authenticated;

-- ===========================================================================
-- Policy helpers: matched duos become visible to each other's members.
-- ===========================================================================
-- Duos in an active match with one of the caller's live duos.
create function public.my_matched_duo_ids() returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select case when m.duo_low in (select public.my_duo_ids()) then m.duo_high else m.duo_low end
  from public.matches as m
  where m.status = 'active'
    and (m.duo_low in (select public.my_duo_ids()) or m.duo_high in (select public.my_duo_ids()))
$$;

revoke all on function public.my_matched_duo_ids() from public, anon;
grant execute on function public.my_matched_duo_ids() to authenticated;

create policy duos_read_matched on public.duos
for select to authenticated
using (id in (select public.my_matched_duo_ids()));

-- People whose profile the caller may read: partners in live duos plus members of actively matched duos.
create or replace function public.my_connection_ids() returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select case when d.member_a = (select auth.uid()) then d.member_b else d.member_a end
  from public.duos as d
  where (select auth.uid()) in (d.member_a, d.member_b) and d.status <> 'dissolved'
  union
  select unnest(array[d.member_a, d.member_b])
  from public.duos as d
  where d.id in (select public.my_matched_duo_ids())
$$;

-- ===========================================================================
-- Match creation (internal).
-- ===========================================================================
-- Creates the match for an active like if the other duo's like back is also active. Returns the match id or null.
create function private.try_match(p_like_id uuid) returns uuid
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_like public.duo_likes;
  v_a public.duos;
  v_b public.duos;
  v_mix text;
  v_match_id uuid;
begin
  select * into v_like from public.duo_likes where id = p_like_id;
  if not found or v_like.status <> 'active' then
    return null;
  end if;
  if not exists (
    select 1 from public.duo_likes
    where from_duo = v_like.to_duo and to_duo = v_like.from_duo and status = 'active'
  ) then
    return null;
  end if;
  -- Things may have changed since the likes: a pause, a block, an edited profile.
  if not private.duo_visible(v_like.from_duo, v_like.to_duo) then
    return null;
  end if;

  select * into v_a from public.duos where id = least(v_like.from_duo, v_like.to_duo);
  select * into v_b from public.duos where id = greatest(v_like.from_duo, v_like.to_duo);

  if v_a.color = v_b.color then
    v_mix := v_a.color;
  else
    select key into v_mix from public.colors
    where kind = 'mix' and parent_low = least(v_a.color, v_b.color) and parent_high = greatest(v_a.color, v_b.color);
  end if;

  -- The unique pair stops a double match if both sides activate at the same moment.
  insert into public.matches (duo_low, duo_high, mix_color)
  values (v_a.id, v_b.id, v_mix)
  on conflict (duo_low, duo_high) do nothing
  returning id into v_match_id;

  if v_match_id is null then
    return null;
  end if;

  -- Unlock the mix for all four people; anyone who already has it keeps their original unlock.
  if v_a.color <> v_b.color then
    insert into public.unlocked_colors (user_id, color, source_match)
    select unnest(array[v_a.member_a, v_a.member_b, v_b.member_a, v_b.member_b]), v_mix, v_match_id
    on conflict (user_id, color) do nothing;
  end if;

  return v_match_id;
end;
$$;

-- Turns a like active (veto window over or partner approved) and tries to match.
create function private.activate_like(p_like_id uuid, p_now timestamptz) returns uuid
language plpgsql
volatile
set search_path = ''
as $$
begin
  update public.duo_likes set status = 'active', decided_at = p_now
  where id = p_like_id and status = 'pending_veto';
  return private.try_match(p_like_id);
end;
$$;

-- Run every minute by pg_cron. Takes the time as an argument so tests can use a fixed clock.
-- Returns the number of matches created.
create function private.process_likes(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_like_id uuid;
  v_matches int := 0;
begin
  for v_like_id in
    select id from public.duo_likes
    where status = 'pending_veto' and veto_deadline <= p_now
    order by veto_deadline
    for update skip locked
  loop
    if private.activate_like(v_like_id, p_now) is not null then
      v_matches := v_matches + 1;
    end if;
  end loop;

  -- Active likes that got no like back in 30 days expire.
  update public.duo_likes set status = 'expired'
  where status = 'active' and coalesce(decided_at, veto_deadline) <= p_now - interval '30 days';

  return v_matches;
end;
$$;

revoke all on function private.try_match(uuid) from public, anon, authenticated;
revoke all on function private.activate_like(uuid, timestamptz) from public, anon, authenticated;
revoke all on function private.process_likes(timestamptz) from public, anon, authenticated;

select cron.schedule('process-likes', '* * * * *', 'select private.process_likes()');

-- ===========================================================================
-- RPCs
-- ===========================================================================

-- Internal: the caller must be a member of a live duo; returns it locked.
create function private.require_my_duo(p_uid uuid, p_duo_id uuid) returns public.duos
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_duo public.duos;
begin
  select * into v_duo from public.duos where id = p_duo_id;
  if not found or p_uid not in (v_duo.member_a, v_duo.member_b) or v_duo.status = 'dissolved' then
    raise exception 'duo not found' using errcode = '42501';
  end if;
  return v_duo;
end;
$$;

revoke all on function private.require_my_duo(uuid, uuid) from public, anon, authenticated;

-- discover_duos(duo_id, limit): compatible duo cards for one of the caller's duos.
-- Never returns who would be "paired" with whom, gender or orientation; distance in whole miles.
create function public.discover_duos(p_duo_id uuid, p_limit int default 20)
returns table (
  duo_id uuid,
  duo_name text,
  color text,
  group_hang_ok boolean,
  distance_miles int,
  members jsonb
)
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_duo public.duos := private.require_my_duo(v_uid, p_duo_id);
  v_location extensions.geography;
  v_remaining int;
  v_returned int;
begin
  if p_limit is null or p_limit < 1 or p_limit > 50 then
    raise exception 'limit must be between 1 and 50' using errcode = '22023';
  end if;
  if v_duo.status <> 'active' then
    raise exception 'this duo isn''t active' using errcode = '22023';
  end if;

  -- Only cards actually returned count toward the 300 a day.
  v_remaining := private.rate_limit_remaining(v_uid, 'discover_cards', interval '1 day', 300);
  if v_remaining <= 0 then
    raise exception 'daily limit reached' using errcode = '54000';
  end if;
  select s.location into v_location from private.profile_sensitive as s where s.user_id = v_uid;

  return query
  with candidates as (
    select
      d.id, d.name, d.color, d.group_hang_ok, d.activated_at,
      (
        select min(extensions.st_distance(v_location, s.location))
        from private.profile_sensitive as s
        where s.user_id in (d.member_a, d.member_b) and s.location is not null
      ) as meters,
      d.member_a, d.member_b
    from public.duos as d
    where d.status = 'active'
      and d.id <> v_duo.id
      and not exists (select 1 from public.duo_likes as l where l.from_duo = v_duo.id and l.to_duo = d.id)
      and not exists (
        select 1 from public.passes as p
        where p.from_duo = v_duo.id and p.to_duo = d.id and p.created_at > now() - interval '90 days'
      )
      and not exists (
        select 1 from public.matches as m
        where m.duo_low = least(v_duo.id, d.id) and m.duo_high = greatest(v_duo.id, d.id)
      )
      and private.duo_visible(v_duo.id, d.id)
  )
  select
    c.id,
    c.name,
    c.color,
    c.group_hang_ok,
    case when c.meters is null then null else greatest(1, round(c.meters / 1609.344))::int end,
    (
      select jsonb_agg(
        jsonb_build_object(
          'id', p.id,
          'first_name', p.first_name,
          'age', private.age_of(p.id),
          'pronouns', to_jsonb(p.pronouns),
          'bio', p.bio,
          'city', p.city
        ) order by p.first_name, p.id
      )
      from public.profiles as p
      where p.id in (c.member_a, c.member_b)
    )
  from candidates as c
  order by c.meters asc nulls last, c.activated_at desc, c.id
  limit least(p_limit, v_remaining);

  get diagnostics v_returned = row_count;
  if v_returned > 0 then
    perform private.take_rate_limit(v_uid, 'discover_cards', interval '1 day', 300, v_returned);
  end if;
end;
$$;

comment on function public.discover_duos is
'Compatible duo cards for one of the caller''s active duos. 1 to 50 per call, 300 cards per person per day.';

-- like_duo(from_duo, to_duo): starts a like with a 24-hour veto window for the other member.
create function public.like_duo(p_from_duo uuid, p_to_duo uuid) returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_duo public.duos := private.require_my_duo(v_uid, p_from_duo);
  v_like_id uuid;
begin
  if not private.duo_visible(v_duo.id, p_to_duo) then
    raise exception 'duo not found' using errcode = '42501';
  end if;
  if exists (
    select 1 from public.matches
    where duo_low = least(v_duo.id, p_to_duo) and duo_high = greatest(v_duo.id, p_to_duo)
  ) then
    raise exception 'you already matched with this duo' using errcode = '22023';
  end if;

  perform private.take_rate_limit(v_duo.id, 'duo_likes', interval '1 day', 200);

  insert into public.duo_likes (from_duo, to_duo, liked_by)
  values (v_duo.id, p_to_duo, v_uid)
  on conflict (from_duo, to_duo) do nothing
  returning id into v_like_id;

  if v_like_id is null then
    raise exception 'your duo already liked this duo' using errcode = '22023';
  end if;

  delete from public.passes where from_duo = v_duo.id and to_duo = p_to_duo;
  return v_like_id;
end;
$$;

comment on function public.like_duo is
'Likes a visible duo for one of the caller''s duos. Pending for 24 hours; 200 likes per duo per day.';

-- pass_duo(from_duo, to_duo): hides a duo from Discover for 90 days.
create function public.pass_duo(p_from_duo uuid, p_to_duo uuid) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_duo public.duos := private.require_my_duo(v_uid, p_from_duo);
begin
  if not exists (select 1 from public.duos where id = p_to_duo) or p_to_duo = v_duo.id then
    raise exception 'duo not found' using errcode = '42501';
  end if;

  insert into public.passes (from_duo, to_duo, passed_by)
  values (v_duo.id, p_to_duo, v_uid)
  on conflict (from_duo, to_duo) do update set passed_by = excluded.passed_by, created_at = now();
end;
$$;

comment on function public.pass_duo is 'Hides a duo from one of the caller''s duos for 90 days.';

-- Internal: the like, locked, if the caller is the other member of the liking duo and the window is open.
create function private.require_vetoable_like(p_uid uuid, p_like_id uuid) returns public.duo_likes
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_like public.duo_likes;
begin
  select l.* into v_like from public.duo_likes as l
  join public.duos as d on d.id = l.from_duo
  where l.id = p_like_id and p_uid in (d.member_a, d.member_b) and d.status <> 'dissolved'
  for update of l;

  if not found then
    raise exception 'like not found' using errcode = '42501';
  end if;
  if v_like.liked_by = p_uid then
    raise exception 'only your friend can decide on this like' using errcode = '42501';
  end if;
  if v_like.status <> 'pending_veto' or v_like.veto_deadline <= now() then
    raise exception 'the veto window has closed' using errcode = '22023';
  end if;
  return v_like;
end;
$$;

revoke all on function private.require_vetoable_like(uuid, uuid) from public, anon, authenticated;

-- veto_like(like_id): the other member stops the like. Nobody outside the duo ever learns of it.
create function public.veto_like(p_like_id uuid) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_like public.duo_likes := private.require_vetoable_like(v_uid, p_like_id);
begin
  update public.duo_likes set status = 'vetoed', decided_at = now() where id = v_like.id;
end;
$$;

-- approve_like(like_id): the other member says "I'm in", ending the window early.
-- Returns the match id if the other duo had already liked back, otherwise null.
create function public.approve_like(p_like_id uuid) returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_like public.duo_likes := private.require_vetoable_like(v_uid, p_like_id);
begin
  return private.activate_like(v_like.id, now());
end;
$$;

comment on function public.veto_like is 'The other member of the liking duo vetoes a like within its 24-hour window.';
comment on function public.approve_like is 'The other member approves a like early; matches at once if the other duo liked back.';

-- unmatch(match_id): any of the four people ends the match for everyone. Mixed colors stay unlocked.
create function public.unmatch(p_match_id uuid) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  update public.matches as m
  set status = 'ended', ended_at = now(), ended_by = v_uid
  where m.id = p_match_id
    and m.status = 'active'
    and exists (
      select 1 from public.duos as d
      where d.id in (m.duo_low, m.duo_high) and v_uid in (d.member_a, d.member_b) and d.status <> 'dissolved'
    );

  if not found then
    raise exception 'match not found' using errcode = '42501';
  end if;
end;
$$;

comment on function public.unmatch is 'Ends an active match for all four people. Unlocked colors stay unlocked.';

-- block_user(user_id): blocks someone across every duo, ends matches you share with them,
-- and dissolves your duo with them if you have one.
create function public.block_user(p_user uuid) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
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

  update public.duos
  set status = 'dissolved', dissolved_at = now()
  where member_a = least(v_uid, p_user) and member_b = greatest(v_uid, p_user) and status <> 'dissolved';
end;
$$;

comment on function public.block_user is
'Blocks a person everywhere: hides them in Discover, ends shared matches and dissolves a shared duo.';

-- accept_invite(code): unchanged from slice 2 except it now refuses a pair where either blocked the other.
create or replace function public.accept_invite(p_code text) returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_code text := upper(btrim(p_code));
  v_invite public.duo_invites;
  v_duo_id uuid;
begin
  if v_code is null or v_code !~ '^[A-HJ-NP-Z2-9]{10}$' then
    raise exception 'invite code is invalid' using errcode = '22023';
  end if;

  select * into v_invite from public.duo_invites
  where code_hash = extensions.digest(v_code, 'sha256')
  for update;

  if not found
    or not exists (select 1 from public.profiles where id = v_invite.inviter and deleted_at is null) then
    raise exception 'invite code is invalid' using errcode = '22023';
  end if;
  if v_invite.used_at is not null then
    raise exception 'invite has already been used' using errcode = '22023';
  end if;
  if v_invite.expires_at <= now() then
    raise exception 'invite has expired' using errcode = '22023';
  end if;
  if v_invite.inviter = v_uid then
    raise exception 'you can''t accept your own invite' using errcode = '22023';
  end if;
  -- Same message as a bad code, so a blocked person can't tell they were blocked.
  if exists (
    select 1 from public.blocks
    where (blocker = v_uid and blocked = v_invite.inviter) or (blocker = v_invite.inviter and blocked = v_uid)
  ) then
    raise exception 'invite code is invalid' using errcode = '22023';
  end if;

  -- Lock both people in a fixed order so concurrent duo changes can't break the limits.
  perform 1 from public.profiles where id in (v_uid, v_invite.inviter) order by id for update;

  if exists (
    select 1 from public.duos as d
    where d.member_a = least(v_uid, v_invite.inviter)
      and d.member_b = greatest(v_uid, v_invite.inviter)
      and d.status <> 'dissolved'
  ) then
    raise exception 'you two are already a duo' using errcode = '22023';
  end if;
  if private.live_duo_count(v_uid) >= 3 then
    raise exception 'you already have 3 duos' using errcode = '22023';
  end if;
  if private.live_duo_count(v_invite.inviter) >= 3 then
    raise exception 'your friend already has 3 duos' using errcode = '22023';
  end if;

  insert into public.duos (member_a, member_b, invited_by)
  values (least(v_uid, v_invite.inviter), greatest(v_uid, v_invite.inviter), v_invite.inviter)
  returning id into v_duo_id;

  update public.duo_invites
  set used_at = now(), used_by = v_uid, duo_id = v_duo_id
  where id = v_invite.id;

  return v_duo_id;
end;
$$;

revoke all on function public.discover_duos(uuid, int) from public, anon;
revoke all on function public.like_duo(uuid, uuid) from public, anon;
revoke all on function public.pass_duo(uuid, uuid) from public, anon;
revoke all on function public.veto_like(uuid) from public, anon;
revoke all on function public.approve_like(uuid) from public, anon;
revoke all on function public.unmatch(uuid) from public, anon;
revoke all on function public.block_user(uuid) from public, anon;
grant execute on function public.discover_duos(uuid, int) to authenticated;
grant execute on function public.like_duo(uuid, uuid) to authenticated;
grant execute on function public.pass_duo(uuid, uuid) to authenticated;
grant execute on function public.veto_like(uuid) to authenticated;
grant execute on function public.approve_like(uuid) to authenticated;
grant execute on function public.unmatch(uuid) to authenticated;
grant execute on function public.block_user(uuid) to authenticated;
