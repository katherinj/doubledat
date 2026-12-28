-- Profile details from the Final Flow (DD-UXD-001 D02a to D02k, DD-TDD-001 sections 5 to 7).
--
-- New answers: height, lifestyle, interests, prompts, whether gender shows, what someone is looking for, and
-- whether Discover may look a little farther. set_up_profile() saves everything in one transaction, so nobody ends
-- up with half a profile; edit_profile() changes it later.
--
-- Gender, who someone wants to meet and their age range can no longer be read by duo partners or matches: the app
-- promises they aren't shown, so the API doesn't return them. my_profile() gives people their own.

-- ===========================================================================
-- Storage
-- ===========================================================================
alter table public.profiles
  -- 3 ft 0 in to 7 ft 11 in.
  add column height_cm int constraint profiles_height_range check (height_cm between 91 and 241),
  add column show_gender boolean not null default true,
  add column drinking text constraint profiles_drinking_choice check (drinking in ('yes', 'socially', 'no')),
  add column smoking text constraint profiles_smoking_choice check (smoking in ('yes', 'sometimes', 'no')),
  add column cannabis text constraint profiles_cannabis_choice check (cannabis in ('yes', 'sometimes', 'no')),
  add column exercise text constraint profiles_exercise_choice check (exercise in ('often', 'sometimes', 'rarely')),
  add column kids text constraint profiles_kids_choice check (kids in ('have', 'want', 'not_sure')),
  add column interests text [] not null default '{}'
    constraint profiles_interests_choice check (
      cardinality(interests) <= 5
      and interests <@ array[
        'brunch', 'trivia', 'karaoke', 'hiking', 'concerts', 'wine_bars', 'bowling', 'mini_golf', 'cooking', 'gaming',
        'dancing', 'coffee', 'beach', 'comedy', 'road_trips', 'thrifting', 'yoga', 'sports'
      ]
    ),
  add column prompts jsonb not null default '[]';

-- What someone is looking for only helps matching, so it stays private like orientation.
alter table private.profile_sensitive
  add column looking_for text
    constraint profile_sensitive_looking_for_choice check (looking_for in ('serious', 'fun', 'friends', 'unsure')),
  add column look_farther boolean not null default false;

-- Up to 3 different prompts, each {"prompt": key, "answer": 1 to 150 characters} and nothing else.
create function private.prompts_valid(p_prompts jsonb) returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_item jsonb;
  v_seen text [] := array[]::text [];
begin
  if p_prompts is null or jsonb_typeof(p_prompts) <> 'array' or jsonb_array_length(p_prompts) > 3 then
    return false;
  end if;
  for v_item in select value from jsonb_array_elements(p_prompts) loop
    if jsonb_typeof(v_item) <> 'object'
      or (select count(*) from jsonb_object_keys(v_item)) <> 2
      or jsonb_typeof(v_item -> 'prompt') is distinct from 'string'
      or jsonb_typeof(v_item -> 'answer') is distinct from 'string'
      or (v_item ->> 'prompt') = any (v_seen)
      or not (v_item ->> 'prompt') = any (array[
        'ideal_double_date', 'friend_describes_me', 'duo_known_for', 'go_to_karaoke', 'never_say_no',
        'best_story', 'perfect_sunday', 'hidden_talent', 'win_me_over', 'debate_topic'
      ])
      or char_length(btrim(v_item ->> 'answer')) not between 1 and 150 then
      return false;
    end if;
    v_seen := v_seen || (v_item ->> 'prompt');
  end loop;
  return true;
end;
$$;

revoke all on function private.prompts_valid(jsonb) from public, anon, authenticated;

alter table public.profiles add constraint profiles_prompts_valid check (private.prompts_valid(prompts));

alter table public.photos drop constraint photos_position_check;
alter table public.photos add constraint photos_position_check check (position between 1 and 6);

-- ===========================================================================
-- Privacy: only what's shown on a profile can be read from the table. RLS still decides whose rows.
-- ===========================================================================
revoke select on public.profiles from authenticated;
grant select (
  id, first_name, pronouns, bio, city, background_color, height_cm, drinking, smoking, cannabis, exercise, kids,
  interests, prompts, created_at, updated_at, deleted_at
) on public.profiles to authenticated;

create function public.my_profile() returns setof public.profiles
language sql
stable
security definer
set search_path = ''
as $$
  select p.* from public.profiles as p where p.id = (select auth.uid()) and p.deleted_at is null
$$;

comment on function public.my_profile is
'The caller''s own profile with every field, or no row. Other people''s gender, who they want to meet and age '
'range can''t be read at all.';

-- ===========================================================================
-- Saving
-- ===========================================================================
create function private.save_profile_details(
  p_user uuid,
  p_show_gender boolean,
  p_height_cm int,
  p_city text,
  p_drinking text,
  p_smoking text,
  p_cannabis text,
  p_exercise text,
  p_kids text,
  p_interests text [],
  p_prompts jsonb,
  p_looking_for text,
  p_look_farther boolean
) returns public.profiles
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_city text := nullif(btrim(p_city), '');
  v_profile public.profiles;
begin
  if p_height_cm is null or p_height_cm not between 91 and 241 then
    raise exception 'height must be 91 to 241 cm' using errcode = '22023';
  end if;
  if v_city is null or char_length(v_city) > 80 then
    raise exception 'city must be 1 to 80 characters' using errcode = '22023';
  end if;
  if cardinality(coalesce(p_interests, '{}')) > 5
    or cardinality(coalesce(p_interests, '{}')) <> (select count(distinct i) from unnest(p_interests) as i) then
    raise exception 'pick up to 5 different interests' using errcode = '22023';
  end if;
  if not private.prompts_valid(p_prompts) or jsonb_array_length(p_prompts) < 1 then
    raise exception 'answer 1 to 3 different prompts in up to 150 characters' using errcode = '22023';
  end if;
  if p_looking_for is null then
    raise exception 'choose what you are looking for' using errcode = '22023';
  end if;

  update private.profile_sensitive
  set looking_for = p_looking_for, look_farther = coalesce(p_look_farther, false), updated_at = now()
  where user_id = p_user;

  update public.profiles
  set show_gender = coalesce(p_show_gender, false),
    height_cm = p_height_cm,
    city = v_city,
    drinking = p_drinking,
    smoking = p_smoking,
    cannabis = p_cannabis,
    exercise = p_exercise,
    kids = p_kids,
    interests = coalesce(p_interests, '{}'),
    prompts = (
      select jsonb_agg(
        jsonb_build_object('prompt', item ->> 'prompt', 'answer', btrim(item ->> 'answer')) order by n
      )
      from jsonb_array_elements(p_prompts) with ordinality as e (item, n)
    ),
    updated_at = now()
  where id = p_user
  returning * into v_profile;
  return v_profile;
exception
  -- A choice the lists above don't have. The app only sends listed ones.
  when check_violation then
    raise exception 'invalid profile answer' using errcode = '22023';
end;
$$;

revoke all on function private.save_profile_details(
  uuid, boolean, int, text, text, text, text, text, text, text [], jsonb, text, boolean
) from public, anon, authenticated;

create function public.set_up_profile(
  p_first_name text,
  p_birthdate date,
  p_gender_identity text [],
  p_show_gender boolean,
  p_height_cm int,
  p_city text,
  p_latitude double precision,
  p_longitude double precision,
  p_interests text [],
  p_prompts jsonb,
  p_interested_in text [],
  p_age_min int,
  p_age_max int,
  p_max_distance_miles int,
  p_look_farther boolean,
  p_looking_for text,
  p_drinking text default null,
  p_smoking text default null,
  p_cannabis text default null,
  p_exercise text default null,
  p_kids text default null
) returns public.profiles
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_profile public.profiles;
begin
  -- Checks who is calling, their age, the device check and the shared fields.
  perform public.complete_profile(
    p_first_name => p_first_name,
    p_birthdate => p_birthdate,
    p_gender_identity => p_gender_identity,
    p_interested_in => p_interested_in,
    p_age_min => p_age_min,
    p_age_max => p_age_max
  );
  if coalesce(cardinality(p_gender_identity), 0) = 0 then
    raise exception 'choose how you identify' using errcode = '22023';
  end if;
  if coalesce(cardinality(p_interested_in), 0) = 0 then
    raise exception 'choose who you want to meet' using errcode = '22023';
  end if;

  v_profile := private.save_profile_details(
    v_uid, p_show_gender, p_height_cm, p_city, p_drinking, p_smoking, p_cannabis, p_exercise, p_kids,
    p_interests, p_prompts, p_looking_for, p_look_farther
  );
  perform public.set_max_distance(p_max_distance_miles);
  -- False when this is a retry within 15 minutes: the location is already saved.
  perform public.update_location(p_latitude, p_longitude);
  return v_profile;
end;
$$;

comment on function public.set_up_profile is
'Creates the caller''s profile with every sign-up answer, in one transaction. Enforces 18+ and validates every field.';

create function public.edit_profile(
  p_first_name text,
  p_pronouns text [],
  p_gender_identity text [],
  p_interested_in text [],
  p_age_min int,
  p_age_max int,
  p_bio text,
  p_show_gender boolean,
  p_height_cm int,
  p_city text,
  p_interests text [],
  p_prompts jsonb,
  p_look_farther boolean,
  p_looking_for text,
  p_drinking text default null,
  p_smoking text default null,
  p_cannabis text default null,
  p_exercise text default null,
  p_kids text default null,
  p_latitude double precision default null,
  p_longitude double precision default null
) returns public.profiles
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_profile public.profiles;
begin
  -- Checks who is calling and the shared fields, and counts toward 30 edits a day.
  perform public.update_profile(
    p_first_name => p_first_name,
    p_pronouns => p_pronouns,
    p_gender_identity => p_gender_identity,
    p_interested_in => p_interested_in,
    p_age_min => p_age_min,
    p_age_max => p_age_max,
    p_bio => p_bio
  );
  v_profile := private.save_profile_details(
    v_uid, p_show_gender, p_height_cm, p_city, p_drinking, p_smoking, p_cannabis, p_exercise, p_kids,
    p_interests, p_prompts, p_looking_for, p_look_farther
  );
  -- Given only when the city changed.
  if p_latitude is not null or p_longitude is not null then
    if not public.update_location(p_latitude, p_longitude) then
      raise exception 'location changed too recently' using errcode = '54000';
    end if;
  end if;
  return v_profile;
end;
$$;

comment on function public.edit_profile is
'Edits the caller''s profile and sign-up answers in one transaction. Never touches birthdate or orientation. '
'Limit: 30 a day.';

-- my_discovery_settings: also returns the two private answers, for Edit profile.
drop function public.my_discovery_settings();
create function public.my_discovery_settings() returns table (
  has_location boolean, max_distance_miles int, look_farther boolean, looking_for text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  return query
  select s.location is not null, s.max_distance_miles, s.look_farther, s.looking_for
  from private.profile_sensitive as s where s.user_id = v_uid;
end;
$$;

comment on function public.my_discovery_settings is
'The caller''s private matching settings, and whether they have a stored location. Never the coordinates.';

revoke all on function public.my_profile() from public, anon;
revoke all on function public.set_up_profile(
  text, date, text [], boolean, int, text, double precision, double precision, text [], jsonb, text [], int, int, int,
  boolean, text, text, text, text, text, text
) from public, anon;
revoke all on function public.edit_profile(
  text, text [], text [], text [], int, int, text, boolean, int, text, text [], jsonb, boolean, text, text, text, text,
  text, text, double precision, double precision
) from public, anon;
revoke all on function public.my_discovery_settings() from public, anon;
grant execute on function public.my_profile() to authenticated;
grant execute on function public.set_up_profile(
  text, date, text [], boolean, int, text, double precision, double precision, text [], jsonb, text [], int, int, int,
  boolean, text, text, text, text, text, text
) to authenticated;
grant execute on function public.edit_profile(
  text, text [], text [], text [], int, int, text, boolean, int, text, text [], jsonb, boolean, text, text, text, text,
  text, text, double precision, double precision
) to authenticated;
grant execute on function public.my_discovery_settings() to authenticated;

-- ===========================================================================
-- Existing functions
-- ===========================================================================

-- check_profile_text: prompt answers go through the same filter. Otherwise unchanged.
CREATE OR REPLACE FUNCTION private.check_profile_text()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  v_new boolean := tg_op = 'INSERT';
begin
  if (v_new or new.first_name is distinct from old.first_name) and not private.text_allowed(new.first_name, true) then
    raise exception 'first name has a word that isn''t allowed' using errcode = '22023';
  end if;
  if (v_new or new.bio is distinct from old.bio) and not private.text_allowed(new.bio) then
    raise exception 'bio has a word that isn''t allowed' using errcode = '22023';
  end if;
  if (v_new or new.city is distinct from old.city) and not private.text_allowed(new.city) then
    raise exception 'city has a word that isn''t allowed' using errcode = '22023';
  end if;
  if (v_new or (new.pronouns, new.gender_identity, new.interested_in)
      is distinct from (old.pronouns, old.gender_identity, old.interested_in))
    and exists (
      select 1 from unnest(new.pronouns || new.gender_identity || new.interested_in) as label
      where not private.text_allowed(label)
    ) then
    raise exception 'a label has a word that isn''t allowed' using errcode = '22023';
  end if;
  if (v_new or new.prompts is distinct from old.prompts)
    and exists (
      select 1 from jsonb_array_elements(new.prompts) as item where not private.text_allowed(item ->> 'answer')
    ) then
    raise exception 'a prompt answer has a word that isn''t allowed' using errcode = '22023';
  end if;
  return new;
end;
$function$;

drop trigger profiles_check_text on public.profiles;
create trigger profiles_check_text
before insert or update of first_name, bio, city, pronouns, gender_identity, interested_in, prompts on public.profiles
for each row execute function private.check_profile_text();

-- add_photo: 6 slots instead of 3. Otherwise unchanged.
CREATE OR REPLACE FUNCTION public.add_photo(p_path text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid := private.require_profile();
  v_position int;
  v_id uuid;
begin
  if p_path is null or p_path !~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|webp)$'
    or split_part(p_path, '/', 1) <> v_uid::text then
    raise exception 'invalid photo' using errcode = '22023';
  end if;
  if not exists (select 1 from storage.objects as o where o.bucket_id = 'photos' and o.name = p_path) then
    raise exception 'photo not uploaded' using errcode = '22023';
  end if;
  if exists (select 1 from public.photos where path = p_path) then
    raise exception 'photo already added' using errcode = '22023';
  end if;

  begin
    perform private.take_rate_limit(v_uid, 'photo_uploads', interval '1 day', 20);
  exception when sqlstate '54000' then
    raise exception 'too many photos today' using errcode = '54000';
  end;

  -- Lock my rows so two uploads at once cannot take the same slot.
  perform 1 from public.photos where user_id = v_uid for update;
  select min(slot) into v_position
  from generate_series(1, 6) as slot
  where not exists (select 1 from public.photos where user_id = v_uid and position = slot);
  if v_position is null then
    raise exception 'too many photos' using errcode = '23514';
  end if;

  insert into public.photos (user_id, path, position) values (v_uid, p_path, v_position) returning id into v_id;
  return v_id;
end;
$function$;

comment on function public.add_photo is
'Registers an uploaded file as one of the caller''s photos. 6 photos at most, 20 uploads a day.';
comment on table public.photos is
'Up to 6 photos per person. Written only through add_photo, remove_photo and reorder_photos; reviewed by staff.';

-- erase_deleted_accounts: clears the new fields too. Otherwise unchanged.
CREATE OR REPLACE FUNCTION private.erase_deleted_accounts(p_now timestamp with time zone DEFAULT now())
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  v_uid uuid;
  v_erased int := 0;
begin
  for v_uid in
    select user_id from private.account_deletions
    where erased_at is null and requested_at <= p_now
    order by requested_at
    for update skip locked
  loop
    -- Messages under an open report stay until the case closes (T-09); purge_ended_chats() removes them after.
    delete from public.messages as msg
    where msg.sender_id = v_uid
      and not exists (
        select 1 from private.reports as r where r.match_id = msg.match_id and r.status <> 'closed'
      );

    delete from public.chat_reads where user_id = v_uid;
    delete from public.unlocked_colors where user_id = v_uid;
    delete from public.duo_likes where liked_by = v_uid;
    delete from public.passes where passed_by = v_uid;
    delete from public.blocks where blocker = v_uid;
    delete from public.duo_invites where inviter = v_uid;
    update public.duo_invites set used_by = null where used_by = v_uid;
    update public.matches set ended_by = null where ended_by = v_uid;
    update private.reports set reporter = null where reporter = v_uid;
    delete from private.rate_limits where subject = v_uid;
    delete from private.profile_sensitive where user_id = v_uid;

    update public.profiles set
      first_name = 'Deleted user',
      pronouns = '{}',
      gender_identity = '{}',
      interested_in = '{}',
      age_min = 18,
      age_max = 99,
      bio = null,
      city = null,
      background_color = 'white',
      show_orientation = false,
      height_cm = null,
      show_gender = true,
      drinking = null,
      smoking = null,
      cannabis = null,
      exercise = null,
      kids = null,
      interests = '{}',
      prompts = '[]',
      updated_at = p_now
    where id = v_uid;

    delete from auth.identities where user_id = v_uid;
    delete from auth.sessions where user_id = v_uid;
    delete from auth.one_time_tokens where user_id = v_uid;
    delete from auth.mfa_factors where user_id = v_uid;
    update auth.users set
      email = null,
      phone = null,
      encrypted_password = '',
      raw_user_meta_data = '{}',
      raw_app_meta_data = '{}',
      banned_until = p_now + interval '100 years',
      deleted_at = p_now
    where id = v_uid;

    update private.account_deletions set erased_at = p_now where user_id = v_uid;
    insert into private.audit_log (actor, action, subject) values (null, 'account_erased', v_uid);
    v_erased := v_erased + 1;
  end loop;

  return v_erased;
end;
$function$;

-- export_my_data: includes the new fields. Otherwise unchanged.
CREATE OR REPLACE FUNCTION public.export_my_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
        'show_gender', p.show_gender,
        'height_cm', p.height_cm,
        'drinking', p.drinking,
        'smoking', p.smoking,
        'cannabis', p.cannabis,
        'exercise', p.exercise,
        'kids', p.kids,
        'interests', p.interests,
        'prompts', p.prompts,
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
        'look_farther', s.look_farther,
        'looking_for', s.looking_for,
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
$function$;

-- discover_duos: when nobody is within the caller's distance and they allow it, looks one fixed step farther.
-- Only fixed steps, so it can't be used to measure a distance (T-01). Compatibility is unchanged.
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
  v_look_farther boolean;
  v_remaining int;
  v_returned int;
begin
  if p_limit is null or p_limit < 1 or p_limit > 50 then
    raise exception 'limit must be between 1 and 50' using errcode = '22023';
  end if;
  if v_duo.status <> 'active' then
    raise exception 'this duo isn''t active' using errcode = '22023';
  end if;
  select s.location, s.max_distance_miles, s.look_farther into v_location, v_max_miles, v_look_farther
  from private.profile_sensitive as s where s.user_id = v_uid;
  if v_location is null then
    raise exception 'location needed' using errcode = '22023';
  end if;
  -- Only cards actually returned count toward the 300 a day.
  v_remaining := private.rate_limit_remaining(v_uid, 'discover_cards', interval '1 day', 300);
  if v_remaining <= 0 then
    raise exception 'daily limit reached' using errcode = '54000';
  end if;
  loop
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
    -- Nothing within their distance: look once more, one fixed step farther, if they said that's fine.
    exit when v_returned > 0 or not v_look_farther;
    v_look_farther := false;
    v_max_miles := case v_max_miles when 5 then 10 when 10 then 25 when 25 then 50 when 50 then 100 else 150 end;
  end loop;
  if v_returned > 0 then
    perform private.take_rate_limit(v_uid, 'discover_cards', interval '1 day', 300, v_returned);
  end if;
end;
$function$;

comment on function public.discover_duos is
'Compatible duos within the caller''s distance, nearest first, as cards with whole miles. If there are none and '
'the caller allows it, looks one step farther. 300 cards a day.';
