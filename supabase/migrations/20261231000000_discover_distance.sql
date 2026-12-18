-- Distance in Discover (DD-TDD-001 sections 6, 7 and 11, T-01).
--
-- Discover now needs the caller's location and shows only duos within the distance they choose. The app sends an
-- approximate location through update_location(); only whole miles ever come back out.

-- ===========================================================================
-- Storage. Private, so nobody else can read how far someone is looking.
-- ===========================================================================
alter table private.profile_sensitive
  -- Fixed choices, so the filter can't be used to measure a distance more finely than the cards already show.
  add column max_distance_miles int not null default 25
    constraint profile_sensitive_max_distance_choice check (max_distance_miles in (5, 10, 25, 50, 100)),
  -- Kept when the location is cleared: clearing must not get around the 15-minute limit.
  add column location_updated_at timestamptz;

create index profile_sensitive_location_idx on private.profile_sensitive using gist (location);

-- ===========================================================================
-- RPCs
-- ===========================================================================

-- One statement, so two calls at once can't both pass the 15-minute check.
create function public.update_location(p_latitude double precision, p_longitude double precision) returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  if p_latitude is null or p_longitude is null then
    raise exception 'latitude and longitude must be given together' using errcode = '22023';
  end if;
  if p_latitude not between -90 and 90 or p_longitude not between -180 and 180 then
    raise exception 'location is out of range' using errcode = '22023';
  end if;

  update private.profile_sensitive as s set
    -- Rounded to 3 decimal places (~100 m) before storing.
    location = extensions.st_setsrid(
      extensions.st_makepoint(round(p_longitude::numeric, 3), round(p_latitude::numeric, 3)), 4326
    )::extensions.geography,
    location_updated_at = now(),
    updated_at = now()
  where s.user_id = v_uid
    and (s.location_updated_at is null or s.location_updated_at <= now() - interval '15 minutes');
  return found;
end;
$$;

comment on function public.update_location is
'Stores the caller''s location, rounded to ~100 m. At most every 15 minutes: returns false, changing nothing, when '
'called sooner.';

create function public.clear_location() returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  update private.profile_sensitive set location = null, updated_at = now() where user_id = v_uid;
end;
$$;

comment on function public.clear_location is
'Deletes the caller''s stored location. Discover stops working for them until they share one again.';

create function public.set_max_distance(p_miles int) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  if p_miles is null or p_miles not in (5, 10, 25, 50, 100) then
    raise exception 'distance must be 5, 10, 25, 50 or 100 miles' using errcode = '22023';
  end if;
  update private.profile_sensitive set max_distance_miles = p_miles, updated_at = now() where user_id = v_uid;
end;
$$;

comment on function public.set_max_distance is
'Sets how far away the duos in the caller''s Discover can be: 5, 10, 25, 50 or 100 miles.';

create function public.my_discovery_settings() returns table (has_location boolean, max_distance_miles int)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  return query
  select s.location is not null, s.max_distance_miles
  from private.profile_sensitive as s where s.user_id = v_uid;
end;
$$;

comment on function public.my_discovery_settings is
'Whether the caller has a stored location, and their Discover distance. Never the coordinates.';

revoke all on function public.update_location(double precision, double precision) from public, anon;
revoke all on function public.clear_location() from public, anon;
revoke all on function public.set_max_distance(int) from public, anon;
revoke all on function public.my_discovery_settings() from public, anon;
grant execute on function public.update_location(double precision, double precision) to authenticated;
grant execute on function public.clear_location() to authenticated;
grant execute on function public.set_max_distance(int) to authenticated;
grant execute on function public.my_discovery_settings() to authenticated;

-- ===========================================================================
-- Existing functions
-- ===========================================================================

-- discover_duos: needs the caller's location, keeps to their distance, and sorts by whole miles so the order
-- doesn't give away finer distances. Otherwise unchanged.
CREATE OR REPLACE FUNCTION public.discover_duos(p_duo_id uuid, p_limit integer DEFAULT 20)
 RETURNS TABLE(duo_id uuid, duo_name text, color text, group_hang_ok boolean, distance_miles integer, members jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid := private.require_profile();
  v_duo public.duos := private.require_my_duo(v_uid, p_duo_id);
  v_location extensions.geography;
  v_max_miles int;
  v_remaining int;
  v_returned int;
begin
  if p_limit is null or p_limit < 1 or p_limit > 50 then
    raise exception 'limit must be between 1 and 50' using errcode = '22023';
  end if;
  if v_duo.status <> 'active' then
    raise exception 'this duo isn''t active' using errcode = '22023';
  end if;
  select s.location, s.max_distance_miles into v_location, v_max_miles
  from private.profile_sensitive as s where s.user_id = v_uid;
  if v_location is null then
    raise exception 'location needed' using errcode = '22023';
  end if;
  -- Only cards actually returned count toward the 300 a day.
  v_remaining := private.rate_limit_remaining(v_uid, 'discover_cards', interval '1 day', 300);
  if v_remaining <= 0 then
    raise exception 'daily limit reached' using errcode = '54000';
  end if;
  return query
  with nearby as materialized (
    select s.user_id, extensions.st_distance(v_location, s.location) as meters
    from private.profile_sensitive as s
    where extensions.st_dwithin(s.location, v_location, v_max_miles * 1609.344)
  ),
  -- A duo is as near as its nearer member.
  nearby_duos as (
    select d.id, min(n.meters) as meters
    from nearby as n
    join public.duos as d on n.user_id in (d.member_a, d.member_b)
    where d.status = 'active'
    group by d.id
  ),
  candidates as (
    select
      d.id, d.name, d.color, d.group_hang_ok, d.activated_at,
      greatest(1, round(nd.meters / 1609.344))::int as miles,
      d.member_a, d.member_b
    from nearby_duos as nd
    join public.duos as d on d.id = nd.id
    where d.id <> v_duo.id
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
    c.miles,
    (
      select jsonb_agg(
        jsonb_build_object(
          'id', p.id,
          'first_name', p.first_name,
          'age', private.age_of(p.id),
          'pronouns', to_jsonb(p.pronouns),
          'bio', p.bio,
          'city', p.city,
          'photo', (
            select ph.path from public.photos as ph
            where ph.user_id = p.id and ph.status <> 'rejected'
            order by ph.position limit 1
          )
        ) order by p.first_name, p.id
      )
      from public.profiles as p
      where p.id in (c.member_a, c.member_b)
    )
  from candidates as c
  order by c.miles, c.activated_at desc, c.id
  limit least(p_limit, v_remaining);
  get diagnostics v_returned = row_count;
  if v_returned > 0 then
    perform private.take_rate_limit(v_uid, 'discover_cards', interval '1 day', 300, v_returned);
  end if;
end;
$function$;

comment on function public.discover_duos is
'Compatible duos within the caller''s distance, nearest first, as cards with whole miles. 300 cards a day.';

-- complete_profile: no longer writes the location. It took one without the 15-minute limit, and erased the stored
-- one when called without. The two parameters stay so the signature doesn't change. Otherwise unchanged.
CREATE OR REPLACE FUNCTION public.complete_profile(p_first_name text, p_birthdate date, p_pronouns text[] DEFAULT '{}'::text[], p_gender_identity text[] DEFAULT '{}'::text[], p_interested_in text[] DEFAULT '{}'::text[], p_age_min integer DEFAULT 18, p_age_max integer DEFAULT 99, p_bio text DEFAULT NULL::text, p_city text DEFAULT NULL::text, p_show_orientation boolean DEFAULT false, p_orientation text[] DEFAULT NULL::text[], p_latitude double precision DEFAULT NULL::double precision, p_longitude double precision DEFAULT NULL::double precision)
 RETURNS profiles
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid := auth.uid();
  v_first_name text := btrim(p_first_name);
  v_bio text := nullif(btrim(p_bio), '');
  v_city text := nullif(btrim(p_city), '');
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

  -- Locations go through update_location(), which limits how often they change (DD-TDD-001 T-01).
  if p_latitude is not null or p_longitude is not null then
    raise exception 'set your location with update_location' using errcode = '22023';
  end if;

  -- The birthdate is fixed once stored: changing it would get around the 18+ check (DD-TDD-001 T-05).
  if exists (
    select 1 from private.profile_sensitive
    where user_id = v_uid and birthdate is distinct from p_birthdate
  ) then
    raise exception 'birthdate cannot be changed' using errcode = '22023';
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

  insert into private.profile_sensitive as s (user_id, birthdate, orientation)
  values (v_uid, p_birthdate, p_orientation)
  on conflict (user_id) do update set
    birthdate = excluded.birthdate,
    orientation = excluded.orientation,
    updated_at = now();

  return v_profile;
end;
$function$;

comment on function public.complete_profile is
'Creates or updates the caller''s profile. Enforces 18+ and validates every field. Never changes the location.';

-- export_my_data: adds the distance setting and when the location was saved. Otherwise unchanged.
create or replace function public.export_my_data() returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_result jsonb;
begin
  begin
    perform private.take_rate_limit(v_uid, 'exports', interval '1 day', 3);
  exception when sqlstate '54000' then
    raise exception 'too many exports today' using errcode = '54000';
  end;

  select jsonb_build_object(
    'format_version', 1,
    'exported_at', now(),
    'account', (
      select jsonb_build_object('email', u.email, 'created_at', u.created_at)
      from auth.users as u where u.id = v_uid
    ),
    'profile', (
      select jsonb_build_object(
        'first_name', p.first_name,
        'pronouns', p.pronouns,
        'gender_identity', p.gender_identity,
        'interested_in', p.interested_in,
        'age_min', p.age_min,
        'age_max', p.age_max,
        'bio', p.bio,
        'city', p.city,
        'background_color', p.background_color,
        'show_orientation', p.show_orientation,
        'created_at', p.created_at,
        'updated_at', p.updated_at
      )
      from public.profiles as p where p.id = v_uid
    ),
    'sensitive', (
      select jsonb_build_object(
        'birthdate', s.birthdate,
        'orientation', s.orientation,
        'location', case when s.location is null then null else jsonb_build_object(
          'latitude', extensions.st_y(s.location::extensions.geometry),
          'longitude', extensions.st_x(s.location::extensions.geometry)
        ) end,
        'location_updated_at', s.location_updated_at,
        'max_distance_miles', s.max_distance_miles,
        'verified_at', s.verified_at
      )
      from private.profile_sensitive as s where s.user_id = v_uid
    ),
    'duos', coalesce((
      select jsonb_agg(jsonb_build_object(
        'name', d.name,
        'partner', partner.first_name,
        'color', d.color,
        'status', d.status,
        'group_hang_ok', d.group_hang_ok,
        'created_at', d.created_at,
        'dissolved_at', d.dissolved_at
      ) order by d.created_at)
      from public.duos as d
      join public.profiles as partner
        on partner.id = case when d.member_a = v_uid then d.member_b else d.member_a end
      where v_uid in (d.member_a, d.member_b)
    ), '[]'::jsonb),
    'unlocked_colors', coalesce((
      select jsonb_agg(jsonb_build_object('color', c.name, 'unlocked_at', uc.unlocked_at) order by uc.unlocked_at)
      from public.unlocked_colors as uc
      join public.colors as c on c.key = uc.color
      where uc.user_id = v_uid
    ), '[]'::jsonb),
    'likes', coalesce((
      select jsonb_agg(jsonb_build_object(
        'as_duo', fd.name, 'liked_duo', td.name, 'status', l.status, 'created_at', l.created_at
      ) order by l.created_at)
      from public.duo_likes as l
      join public.duos as fd on fd.id = l.from_duo
      join public.duos as td on td.id = l.to_duo
      where l.liked_by = v_uid
    ), '[]'::jsonb),
    'passes', coalesce((
      select jsonb_agg(jsonb_build_object('as_duo', fd.name, 'passed_duo', td.name, 'created_at', ps.created_at)
        order by ps.created_at)
      from public.passes as ps
      join public.duos as fd on fd.id = ps.from_duo
      join public.duos as td on td.id = ps.to_duo
      where ps.passed_by = v_uid
    ), '[]'::jsonb),
    'matches', coalesce((
      select jsonb_agg(jsonb_build_object(
        'as_duo', mine.name, 'with_duo', theirs.name, 'chat_color', c.name,
        'status', m.status, 'created_at', m.created_at, 'ended_at', m.ended_at
      ) order by m.created_at)
      from public.matches as m
      join public.duos as mine
        on mine.id in (m.duo_low, m.duo_high) and v_uid in (mine.member_a, mine.member_b)
      join public.duos as theirs
        on theirs.id in (m.duo_low, m.duo_high) and theirs.id <> mine.id
      join public.colors as c on c.key = m.mix_color
    ), '[]'::jsonb),
    'messages_sent', coalesce((
      select jsonb_agg(jsonb_build_object(
        'chat_with', theirs.name, 'body', msg.body, 'created_at', msg.created_at, 'deleted_at', msg.deleted_at
      ) order by msg.created_at)
      from public.messages as msg
      join public.matches as m on m.id = msg.match_id
      join public.duos as theirs
        on theirs.id in (m.duo_low, m.duo_high) and v_uid not in (theirs.member_a, theirs.member_b)
      where msg.sender_id = v_uid
    ), '[]'::jsonb),
    'blocks', coalesce((
      select jsonb_agg(jsonb_build_object('blocked', p.first_name, 'created_at', b.created_at) order by b.created_at)
      from public.blocks as b
      join public.profiles as p on p.id = b.blocked
      where b.blocker = v_uid
    ), '[]'::jsonb),
    'reports_filed', coalesce((
      select jsonb_agg(jsonb_build_object(
        'about', r.target_type, 'reason', r.reason, 'details', r.details,
        'also_blocked', r.blocked, 'status', r.status, 'created_at', r.created_at
      ) order by r.created_at)
      from private.reports as r
      where r.reporter = v_uid
    ), '[]'::jsonb)
  ) into v_result;

  return v_result;
end;
$$;
