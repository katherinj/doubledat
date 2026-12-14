-- Photos no longer wait for review (founder decision, 2026-12-14): an uploaded photo is visible straight away to
-- the same people as before, and Discover needs each person to have one. Moderation can still reject a photo
-- later, which hides it again, so "visible" now means "not rejected". The status column and
-- private.review_photo() stay for that.

-- Who may read a photo row: the owner, or anyone allowed to see that person while the photo isn't rejected.
drop policy photos_read on public.photos;

create policy photos_read on public.photos
for select to authenticated
using (
  user_id = (select auth.uid())
  or (status <> 'rejected' and public.can_see_person(user_id))
);

create or replace function public.photo_path_visible(p_path text) returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.photos as p
    where p.path = p_path and p.status <> 'rejected' and public.can_see_person(p.user_id)
  )
$$;

comment on function public.can_see_person is
'True when the caller may see p_person''s photos (any not rejected). Used by the photos and storage read policies.';

-- Discover: a duo appears only when both people have a photo that isn't rejected.
create function private.has_photo(p_user uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (select 1 from public.photos where user_id = p_user and status <> 'rejected')
$$;

revoke all on function private.has_photo(uuid) from public, anon, authenticated;

create or replace function private.duo_visible(mine uuid, other uuid) returns boolean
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
      and private.has_photo(do_.member_a)
      and private.has_photo(do_.member_b)
      and not private.duos_blocked(dm.id, do_.id)
      and private.duos_compatible(dm.id, do_.id)
    from public.duos as dm, public.duos as do_
    where dm.id = mine and do_.id = other
  ), false)
$$;

drop function private.has_approved_photo(uuid);

-- discover_duos: each member's photo is their main photo that isn't rejected. Otherwise unchanged.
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
  order by c.meters asc nulls last, c.activated_at desc, c.id
  limit least(p_limit, v_remaining);
  get diagnostics v_returned = row_count;
  if v_returned > 0 then
    perform private.take_rate_limit(v_uid, 'discover_cards', interval '1 day', 300, v_returned);
  end if;
end;
$function$;
