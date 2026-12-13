-- Slice 2: colors, duos, invites and color unlocks.
-- See docs/DD-UXD-001 sections 6.2 and 6.4 (colors), docs/DD-TDD-001 sections 5, 6 and 7.
-- Duo flow (D03): create_invite() -> friend calls accept_invite(code), creating a pending duo ->
-- the inviter calls create_duo(duo_id, name, color), which activates it and unlocks the color for both.

-- ===========================================================================
-- public.colors: reference data for every color the app knows.
-- ===========================================================================
create type public.color_kind as enum ('base', 'duo', 'mix');

create table public.colors (
  key text primary key check (key ~ '^[a-z_]{1,30}$'),
  name text not null unique check (char_length(name) between 1 and 30),
  kind public.color_kind not null,
  hex text not null check (hex ~ '^#[0-9A-F]{6}$'),
  tint_hex text not null check (tint_hex ~ '^#[0-9A-F]{6}$'),
  -- Mixes only: the two duo colors that make it, in sorted order.
  parent_low text references public.colors (key),
  parent_high text references public.colors (key),
  sort_order int not null unique,
  check ((kind = 'mix') = (parent_low is not null and parent_high is not null)),
  check (parent_low < parent_high),
  unique (parent_low, parent_high)
);

create index colors_parent_high_idx on public.colors (parent_high);

comment on table public.colors is
'Every app color: white, the 6 duo colors and the 15 named mixes. Names and values from DD-UXD-001 6.2 and 6.4.';

insert into public.colors (key, name, kind, hex, tint_hex, parent_low, parent_high, sort_order) values
  ('white', 'White', 'base', '#FFFFFF', '#FFFFFF', null, null, 0),
  ('pink', 'Pink', 'duo', '#F8C8DC', '#FDE7EF', null, null, 10),
  ('blue', 'Blue', 'duo', '#BFDDF5', '#E4F1FB', null, null, 11),
  ('mint', 'Mint', 'duo', '#C8EBD9', '#E6F6EE', null, null, 12),
  ('peach', 'Peach', 'duo', '#FBD9C4', '#FDEDE3', null, null, 13),
  ('lavender', 'Lavender', 'duo', '#DCD2F0', '#EFEAF9', null, null, 14),
  ('butter', 'Butter', 'duo', '#FBEFB8', '#FDF7DC', null, null, 15),
  ('cotton_candy', 'Cotton candy', 'mix', '#DCD3E9', '#F0EDF6', 'blue', 'pink', 20),
  ('rose_quartz', 'Rose quartz', 'mix', '#E0DADB', '#F2EFF0', 'mint', 'pink', 21),
  ('peach_blossom', 'Peach blossom', 'mix', '#FAD1D0', '#FDECEB', 'peach', 'pink', 22),
  ('orchid', 'Orchid', 'mix', '#EACDE6', '#F6EAF4', 'lavender', 'pink', 23),
  ('strawberry_shortcake', 'Strawberry shortcake', 'mix', '#FADCCA', '#FDF0E9', 'butter', 'pink', 24),
  ('sea_glass', 'Sea glass', 'mix', '#C4E4E7', '#E6F4F5', 'blue', 'mint', 25),
  ('morning_mist', 'Morning mist', 'mix', '#DDDBDD', '#F1F0F1', 'blue', 'peach', 26),
  ('periwinkle', 'Periwinkle', 'mix', '#CED8F3', '#EAEFFA', 'blue', 'lavender', 27),
  ('sage', 'Sage', 'mix', '#DDE6D7', '#F1F4EE', 'blue', 'butter', 28),
  ('chamomile', 'Chamomile', 'mix', '#E2E2CF', '#F3F3EB', 'mint', 'peach', 29),
  ('cloud', 'Cloud', 'mix', '#D2DFE5', '#ECF2F4', 'lavender', 'mint', 30),
  ('honeydew', 'Honeydew', 'mix', '#E2EDC9', '#F3F7E8', 'butter', 'mint', 31),
  ('rosewater', 'Rosewater', 'mix', '#ECD6DA', '#F7EEEF', 'lavender', 'peach', 32),
  ('apricot', 'Apricot', 'mix', '#FBE4BE', '#FDF4E4', 'butter', 'peach', 33),
  ('oat_milk', 'Oat milk', 'mix', '#ECE1D4', '#F7F2ED', 'butter', 'lavender', 34);

alter table public.colors enable row level security;
alter table public.colors force row level security;

create policy colors_read on public.colors
for select to authenticated
using (true);

revoke all on public.colors from anon, authenticated;
grant select on public.colors to authenticated;

-- ===========================================================================
-- profiles.background_color: any known color (FK); "only unlocked colors" is enforced by set_background().
-- Every existing value ('white' + 6 duo colors) is in public.colors, so this is safe on live data.
-- ===========================================================================
alter table public.profiles drop constraint profiles_background_color_check;
alter table public.profiles
add constraint profiles_background_color_fkey
foreign key (background_color) references public.colors (key);
create index profiles_background_color_idx on public.profiles (background_color);

-- ===========================================================================
-- public.duos
-- ===========================================================================
create type public.duo_status as enum ('pending', 'active', 'paused', 'dissolved');

create table public.duos (
  id uuid primary key default gen_random_uuid(),
  member_a uuid not null references public.profiles (id),
  member_b uuid not null references public.profiles (id),
  invited_by uuid not null references public.profiles (id),
  name text check (char_length(name) between 1 and 40),
  color text references public.colors (key)
  check (color in ('pink', 'blue', 'mint', 'peach', 'lavender', 'butter')),
  status public.duo_status not null default 'pending',
  group_hang_ok boolean not null default false,
  created_at timestamptz not null default now(),
  activated_at timestamptz,
  dissolved_at timestamptz,
  check (member_a < member_b),
  check (invited_by in (member_a, member_b)),
  -- Once set up, a duo always has a color.
  check (status in ('pending', 'dissolved') or color is not null),
  check ((status = 'dissolved') = (dissolved_at is not null))
);

comment on table public.duos is
'Two friends who date together. Created pending by accept_invite(), activated by create_duo().';

-- Two people can have only one live duo together; they can form a new one after dissolving.
create unique index duos_live_pair_key on public.duos (member_a, member_b)
where status <> 'dissolved';
create index duos_member_a_idx on public.duos (member_a);
create index duos_member_b_idx on public.duos (member_b);
create index duos_invited_by_idx on public.duos (invited_by);
create index duos_color_idx on public.duos (color);

alter table public.duos enable row level security;
alter table public.duos force row level security;

-- Members see their own duos, including dissolved ones (history). Other duos come from discover RPCs later.
create policy duos_read_members on public.duos
for select to authenticated
using ((select auth.uid()) in (member_a, member_b));

revoke all on public.duos from anon, authenticated;
grant select on public.duos to authenticated;

-- ===========================================================================
-- public.duo_invites: only a SHA-256 hash of the code is stored.
-- ===========================================================================
create table public.duo_invites (
  id uuid primary key default gen_random_uuid(),
  inviter uuid not null references public.profiles (id) on delete cascade,
  code_hash bytea not null unique,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '7 days',
  used_at timestamptz,
  used_by uuid references public.profiles (id) on delete set null,
  duo_id uuid references public.duos (id) on delete set null,
  check (expires_at > created_at),
  check (used_at is not null or (used_by is null and duo_id is null))
);

create index duo_invites_inviter_created_idx on public.duo_invites (inviter, created_at desc);
create index duo_invites_used_by_idx on public.duo_invites (used_by);
create index duo_invites_duo_id_idx on public.duo_invites (duo_id);

alter table public.duo_invites enable row level security;
alter table public.duo_invites force row level security;

create policy duo_invites_read_inviter on public.duo_invites
for select to authenticated
using (inviter = (select auth.uid()));

-- Column-level grant: the code hash is never readable from the API.
revoke all on public.duo_invites from anon, authenticated;
grant select (id, inviter, created_at, expires_at, used_at, used_by, duo_id)
on public.duo_invites to authenticated;

-- ===========================================================================
-- public.unlocked_colors: written only by create_duo() (and, in slice 3, match creation).
-- ===========================================================================
create table public.unlocked_colors (
  user_id uuid not null references public.profiles (id) on delete cascade,
  color text not null references public.colors (key) check (color <> 'white'),
  source_duo uuid references public.duos (id) on delete set null,
  unlocked_at timestamptz not null default now(),
  primary key (user_id, color)
);

create index unlocked_colors_color_idx on public.unlocked_colors (color);
create index unlocked_colors_source_duo_idx on public.unlocked_colors (source_duo);

alter table public.unlocked_colors enable row level security;
alter table public.unlocked_colors force row level security;

create policy unlocked_colors_read_self on public.unlocked_colors
for select to authenticated
using (user_id = (select auth.uid()));

revoke all on public.unlocked_colors from anon, authenticated;
grant select on public.unlocked_colors to authenticated;

-- ===========================================================================
-- Helpers used by policies (public so policies can call them; read-only, caller-scoped).
-- ===========================================================================
create function public.my_duo_ids() returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select d.id from public.duos as d
  where (select auth.uid()) in (d.member_a, d.member_b) and d.status <> 'dissolved'
$$;

-- People whose profile the caller may read: partners in live duos (match members are added in slice 3).
create function public.my_connection_ids() returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select case when d.member_a = (select auth.uid()) then d.member_b else d.member_a end
  from public.duos as d
  where (select auth.uid()) in (d.member_a, d.member_b) and d.status <> 'dissolved'
$$;

revoke all on function public.my_duo_ids() from public, anon;
revoke all on function public.my_connection_ids() from public, anon;
grant execute on function public.my_duo_ids() to authenticated;
grant execute on function public.my_connection_ids() to authenticated;

-- Profiles: yourself plus your duo partners.
drop policy profiles_read_self on public.profiles;
create policy profiles_read on public.profiles
for select to authenticated
using (
  deleted_at is null
  and (id = (select auth.uid()) or id in (select public.my_connection_ids()))
);

-- Internal helper: live (non-dissolved) duo count for a person.
create function private.live_duo_count(p_user uuid) returns int
language sql
stable
set search_path = ''
as $$
  select count(*)::int from public.duos as d
  where p_user in (d.member_a, d.member_b) and d.status <> 'dissolved'
$$;

revoke all on function private.live_duo_count(uuid) from public, anon, authenticated;

-- Internal helper: the caller must have a live profile.
create function private.require_profile() returns uuid
language plpgsql
stable
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if not exists (select 1 from public.profiles where id = v_uid and deleted_at is null) then
    raise exception 'complete your profile first' using errcode = '42501';
  end if;
  return v_uid;
end;
$$;

revoke all on function private.require_profile() from public, anon, authenticated;

-- ===========================================================================
-- RPCs
-- ===========================================================================

-- create_invite(): returns a one-time, 10-character code. Only its SHA-256 hash is stored.
create function public.create_invite()
returns table (invite_id uuid, code text, expires_at timestamptz)
language plpgsql
volatile
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  -- 32 symbols (no I, O, 0, 1) so each random byte maps without bias.
  c_alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_uid uuid := private.require_profile();
  v_bytes bytea;
  v_code text := '';
  v_invite public.duo_invites;
begin
  -- Serialize concurrent calls by the same person so the limits can't be raced.
  perform 1 from public.profiles where id = v_uid for update;

  if private.live_duo_count(v_uid) >= 3 then
    raise exception 'you already have 3 duos' using errcode = '22023';
  end if;
  if (
    select count(*) from public.duo_invites as i
    where i.inviter = v_uid and i.used_at is null and i.expires_at > now()
  ) >= 5 then
    raise exception 'you have too many open invites' using errcode = '22023';
  end if;
  if (
    select count(*) from public.duo_invites as i
    where i.inviter = v_uid and i.created_at > now() - interval '24 hours'
  ) >= 20 then
    raise exception 'daily invite limit reached' using errcode = '22023';
  end if;

  v_bytes := extensions.gen_random_bytes(10);
  for i in 0..9 loop
    v_code := v_code || substr(c_alphabet, (get_byte(v_bytes, i) % 32) + 1, 1);
  end loop;

  insert into public.duo_invites (inviter, code_hash)
  values (v_uid, extensions.digest(v_code, 'sha256'))
  returning * into v_invite;

  return query select v_invite.id, v_code, v_invite.expires_at;
end;
$$;

comment on function public.create_invite is
'Creates a one-time duo invite code (7-day expiry). Limits: under 3 live duos, 5 open invites, 20 per day.';

-- accept_invite(code): the friend joins; creates a pending duo for the inviter to set up.
create function public.accept_invite(p_code text) returns uuid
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

comment on function public.accept_invite is
'Accepts a duo invite: validates the code and both people''s duo limits, then creates a pending duo.';

-- create_duo(duo_id, name, color): the inviter names the duo and picks its color; unlocks it for both.
create function public.create_duo(p_duo_id uuid, p_name text, p_color text) returns public.duos
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_name text := nullif(btrim(p_name), '');
  v_duo public.duos;
begin
  select * into v_duo from public.duos where id = p_duo_id for update;

  if not found or v_uid not in (v_duo.member_a, v_duo.member_b) then
    raise exception 'duo not found' using errcode = '42501';
  end if;
  if v_duo.invited_by <> v_uid then
    raise exception 'only the person who sent the invite can set up the duo' using errcode = '42501';
  end if;
  if v_duo.status <> 'pending' then
    raise exception 'duo is already set up' using errcode = '22023';
  end if;
  if char_length(v_name) > 40 then
    raise exception 'duo name must be 40 characters or fewer' using errcode = '22023';
  end if;
  if not exists (select 1 from public.colors where key = p_color and kind = 'duo') then
    raise exception 'pick one of the six duo colors' using errcode = '22023';
  end if;

  perform 1 from public.profiles where id in (v_duo.member_a, v_duo.member_b) order by id for update;

  -- Two duos a person belongs to can't share a color (DD-UXD-001 6.2, rule 4).
  if exists (
    select 1 from public.duos as d
    where d.id <> v_duo.id
      and d.status <> 'dissolved'
      and d.color = p_color
      and (d.member_a in (v_duo.member_a, v_duo.member_b) or d.member_b in (v_duo.member_a, v_duo.member_b))
  ) then
    raise exception 'one of you already has a duo in this color' using errcode = '22023';
  end if;

  update public.duos
  set status = 'active', name = v_name, color = p_color, activated_at = now()
  where id = v_duo.id
  returning * into v_duo;

  insert into public.unlocked_colors (user_id, color, source_duo)
  values (v_duo.member_a, p_color, v_duo.id), (v_duo.member_b, p_color, v_duo.id)
  on conflict (user_id, color) do nothing;

  return v_duo;
end;
$$;

comment on function public.create_duo is
'Inviter sets up a pending duo: name and color. Activates it and unlocks the color for both members.';

-- set_background(color): white or any color the caller has unlocked.
create function public.set_background(p_color text) returns text
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  if p_color is distinct from 'white' and not exists (
    select 1 from public.unlocked_colors where user_id = v_uid and color = p_color
  ) then
    raise exception 'that color isn''t unlocked yet' using errcode = '22023';
  end if;

  update public.profiles set background_color = p_color, updated_at = now() where id = v_uid;
  return p_color;
end;
$$;

comment on function public.set_background is 'Sets the caller''s app background to white or an unlocked color.';

revoke all on function public.create_invite() from public, anon;
revoke all on function public.accept_invite(text) from public, anon;
revoke all on function public.create_duo(uuid, text, text) from public, anon;
revoke all on function public.set_background(text) from public, anon;
grant execute on function public.create_invite() to authenticated;
grant execute on function public.accept_invite(text) to authenticated;
grant execute on function public.create_duo(uuid, text, text) to authenticated;
grant execute on function public.set_background(text) to authenticated;
