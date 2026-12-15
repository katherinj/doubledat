-- Editing your profile from Me (DD-UXD-001 D14 -> D02).
--
-- complete_profile() is an upsert, so calling it again could change a stored birthdate. It now refuses a
-- different birthdate once one is stored; everything else about it is unchanged.
-- update_profile() edits the public profile only: name, pronouns, identity, who you're interested in, age range
-- and bio. It never touches birthdate, orientation or location.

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

  insert into private.profile_sensitive as s (user_id, birthdate, orientation, location)
  values (v_uid, p_birthdate, p_orientation, v_location)
  on conflict (user_id) do update set
    birthdate = excluded.birthdate,
    orientation = excluded.orientation,
    location = excluded.location,
    updated_at = now();

  return v_profile;
end;
$function$;

create function public.update_profile(
  p_first_name text,
  p_pronouns text [] default '{}',
  p_gender_identity text [] default '{}',
  p_interested_in text [] default '{}',
  p_age_min int default 18,
  p_age_max int default 99,
  p_bio text default null
) returns public.profiles
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_first_name text := btrim(p_first_name);
  v_bio text := nullif(btrim(p_bio), '');
  v_profile public.profiles;
begin
  if v_first_name is null or char_length(v_first_name) not between 1 and 40 then
    raise exception 'first name must be 1 to 40 characters' using errcode = '22023';
  end if;

  if not (
    private.labels_valid(coalesce(p_pronouns, '{}'))
    and private.labels_valid(coalesce(p_gender_identity, '{}'))
    and private.labels_valid(coalesce(p_interested_in, '{}'))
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

  perform private.take_rate_limit(v_uid, 'profile_updates', interval '1 day', 30);

  update public.profiles
  set first_name = v_first_name,
    pronouns = coalesce(p_pronouns, '{}'),
    gender_identity = coalesce(p_gender_identity, '{}'),
    interested_in = coalesce(p_interested_in, '{}'),
    age_min = p_age_min,
    age_max = p_age_max,
    bio = v_bio,
    updated_at = now()
  where id = v_uid
  returning * into v_profile;

  return v_profile;
end;
$$;

comment on function public.update_profile is
'Edits the caller''s public profile (name, pronouns, identity, interested in, age range, bio). Never touches '
'birthdate, orientation or location. Limit: 30 a day.';

revoke all on function public.update_profile(text, text [], text [], text [], int, int, text) from public, anon;
grant execute on function public.update_profile(text, text [], text [], text [], int, int, text) to authenticated;
