-- Slice 1: database foundation.
-- Personal profiles (public, RLS-protected) and sensitive profile data (private schema, no API access).
-- See docs/DD-TDD-001 sections 5, 7 and 10.

create extension if not exists pgcrypto with schema extensions;
create extension if not exists postgis with schema extensions;

-- ---------------------------------------------------------------------------
-- private schema: never exposed through the API; only security definer functions read it.
-- ---------------------------------------------------------------------------
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- public.profiles: one row per person.
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  first_name text not null check (char_length(first_name) between 1 and 40),
  pronouns text [] not null default '{}' check (cardinality(pronouns) <= 10),
  gender_identity text [] not null default '{}' check (cardinality(gender_identity) <= 10),
  interested_in text [] not null default '{}' check (cardinality(interested_in) <= 10),
  age_min int not null default 18 check (age_min >= 18),
  age_max int not null default 99 check (age_max <= 99 and age_max >= age_min),
  bio text check (char_length(bio) <= 300),
  city text check (char_length(city) <= 80),
  -- Limited here to the known palette; "only colors you've unlocked" is enforced by set_background()
  -- because a check constraint cannot look at another table.
  background_color text not null default 'white'
  check (background_color in ('white', 'pink', 'blue', 'mint', 'peach', 'lavender', 'butter')),
  show_orientation boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

comment on table public.profiles is
'One personal profile per person. Written only through complete_profile(); read under RLS.';

alter table public.profiles enable row level security;
alter table public.profiles force row level security;

-- Reads: yourself only for now. Duo partners and match members are added with duos (slice 2).
create policy profiles_read_self on public.profiles
for select to authenticated
using (id = (select auth.uid()) and deleted_at is null);

-- No direct writes: complete_profile() validates every field.
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;

-- ---------------------------------------------------------------------------
-- private.profile_sensitive: birthdate, orientation, location, verification.
-- ---------------------------------------------------------------------------
create table private.profile_sensitive (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  -- 18+ is checked by complete_profile() against today's date; this is a sanity bound only.
  birthdate date not null check (birthdate >= date '1900-01-01'),
  orientation text [] check (cardinality(orientation) <= 10),
  -- Stored rounded to ~100 m (3 decimal places); exact coordinates are never kept.
  location extensions.geography (point, 4326),
  verified_at timestamptz,
  updated_at timestamptz not null default now()
);

-- Defense in depth: even if someone grants access to the schema by mistake, rows stay hidden.
alter table private.profile_sensitive enable row level security;
alter table private.profile_sensitive force row level security;
revoke all on private.profile_sensitive from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Validation helper for self-described label lists (pronouns, genders, orientation).
-- ---------------------------------------------------------------------------
create function private.labels_valid(labels text []) returns boolean
language sql
immutable
set search_path = ''
as $$
  select labels is null
    or (
      cardinality(labels) <= 10
      and not exists (
        select 1 from unnest(labels) as l
        where l is null or char_length(btrim(l)) not between 1 and 40
      )
    )
$$;

revoke all on function private.labels_valid(text []) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- complete_profile(): creates or updates the caller's profile and sensitive data in one transaction.
-- ---------------------------------------------------------------------------
create function public.complete_profile(
  p_first_name text,
  p_birthdate date,
  p_pronouns text [] default '{}',
  p_gender_identity text [] default '{}',
  p_interested_in text [] default '{}',
  p_age_min int default 18,
  p_age_max int default 99,
  p_bio text default null,
  p_city text default null,
  p_show_orientation boolean default false,
  p_orientation text [] default null,
  p_latitude double precision default null,
  p_longitude double precision default null
) returns public.profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_first_name text := btrim(p_first_name);
  v_bio text := nullif(btrim(p_bio), '');
  v_city text := nullif(btrim(p_city), '');
  v_location extensions.geography;
  v_profile public.profiles;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  if exists (select 1 from public.profiles where id = v_uid and deleted_at is not null) then
    raise exception 'account is being deleted' using errcode = '42501';
  end if;

  if v_first_name is null or char_length(v_first_name) not between 1 and 40 then
    raise exception 'first name must be 1 to 40 characters' using errcode = '22023';
  end if;

  if p_birthdate is null or p_birthdate > current_date then
    raise exception 'birthdate is invalid' using errcode = '22023';
  end if;
  if p_birthdate > (current_date - interval '18 years')::date then
    raise exception 'you must be 18 or older' using errcode = '22023';
  end if;

  if not (
    private.labels_valid(coalesce(p_pronouns, '{}'))
    and private.labels_valid(coalesce(p_gender_identity, '{}'))
    and private.labels_valid(coalesce(p_interested_in, '{}'))
    and private.labels_valid(p_orientation)
  ) then
    raise exception 'each list allows up to 10 labels of 1 to 40 characters' using errcode = '22023';
  end if;

  if p_age_min is null or p_age_max is null
    or p_age_min < 18 or p_age_max > 99 or p_age_max < p_age_min then
    raise exception 'age range must be within 18 to 99' using errcode = '22023';
  end if;

  if char_length(v_bio) > 300 then
    raise exception 'bio must be 300 characters or fewer' using errcode = '22023';
  end if;
  if char_length(v_city) > 80 then
    raise exception 'city must be 80 characters or fewer' using errcode = '22023';
  end if;

  if (p_latitude is null) <> (p_longitude is null) then
    raise exception 'latitude and longitude must be given together' using errcode = '22023';
  end if;
  if p_latitude is not null then
    if p_latitude not between -90 and 90 or p_longitude not between -180 and 180 then
      raise exception 'location is out of range' using errcode = '22023';
    end if;
    -- Round to 3 decimal places (~100 m) before storing.
    v_location := extensions.st_setsrid(
      extensions.st_makepoint(round(p_longitude::numeric, 3), round(p_latitude::numeric, 3)),
      4326
    )::extensions.geography;
  end if;

  insert into public.profiles as p (
    id, first_name, pronouns, gender_identity, interested_in,
    age_min, age_max, bio, city, show_orientation
  ) values (
    v_uid, v_first_name, coalesce(p_pronouns, '{}'), coalesce(p_gender_identity, '{}'),
    coalesce(p_interested_in, '{}'), p_age_min, p_age_max, v_bio, v_city,
    coalesce(p_show_orientation, false)
  )
  on conflict (id) do update set
    first_name = excluded.first_name,
    pronouns = excluded.pronouns,
    gender_identity = excluded.gender_identity,
    interested_in = excluded.interested_in,
    age_min = excluded.age_min,
    age_max = excluded.age_max,
    bio = excluded.bio,
    city = excluded.city,
    show_orientation = excluded.show_orientation,
    updated_at = now()
  returning p.* into v_profile;

  insert into private.profile_sensitive as s (user_id, birthdate, orientation, location)
  values (v_uid, p_birthdate, p_orientation, v_location)
  on conflict (user_id) do update set
    birthdate = excluded.birthdate,
    orientation = excluded.orientation,
    location = excluded.location,
    updated_at = now();

  return v_profile;
end;
$$;

comment on function public.complete_profile is
'Creates or updates the caller''s profile. Enforces 18+, validates every field, rounds location to ~100 m.';

revoke all on function public.complete_profile(
  text, date, text [], text [], text [], int, int, text, text, boolean, text [], double precision, double precision
) from public, anon;
grant execute on function public.complete_profile(
  text, date, text [], text [], text [], int, int, text, text, boolean, text [], double precision, double precision
) to authenticated;
