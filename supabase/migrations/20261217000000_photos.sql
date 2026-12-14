-- Slice 10: profile photos (DD-TDD-001 section 9, FR-02, D02).
--
-- Files live in one private Storage bucket, `photos`, under `<user_id>/<uuid>.jpg`. The doc sketches a pending and
-- an approved bucket, but Postgres cannot move files between buckets; instead each file has a row in
-- public.photos whose status decides who may read it. Other people can read a photo only once it is approved and
-- only if they may see its owner, and they only ever get signed URLs that expire in an hour (T-03).
-- Approval is manual for now (private.review_photo); automated moderation is a later slice.

-- ---------------------------------------------------------------------------
-- public.photos
-- ---------------------------------------------------------------------------
create type public.photo_status as enum ('pending', 'approved', 'rejected');

create table public.photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  path text not null unique
  check (path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|webp)$'),
  position int not null check (position between 1 and 3),
  status public.photo_status not null default 'pending',
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  -- A photo lives in its owner's folder.
  check (split_part(path, '/', 1) = user_id::text),
  -- Deferred so reorder_photos can swap positions inside one statement.
  unique (user_id, position) deferrable initially deferred
);

comment on table public.photos is
'Up to 3 photos per person. Written only through add_photo, remove_photo and reorder_photos; reviewed by staff.';

create index photos_review_queue_idx on public.photos (created_at) where status = 'pending';

alter table public.photos enable row level security;
alter table public.photos force row level security;
revoke all on public.photos from anon, authenticated;
grant select on public.photos to authenticated;

-- ---------------------------------------------------------------------------
-- Who may see a person's approved photos: themselves, their duo partners, people in a match with one of their
-- duos, and members of a duo that one of their live duos can see in Discover (or is waiting on in the Inbox).
-- ---------------------------------------------------------------------------
create function public.can_see_person(p_person uuid) returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_person = (select auth.uid())
    or p_person in (select public.my_connection_ids())
    or exists (
      select 1
      from public.duos as mine
      join public.duos as theirs on p_person in (theirs.member_a, theirs.member_b) and theirs.status <> 'dissolved'
      where (select auth.uid()) in (mine.member_a, mine.member_b) and mine.status <> 'dissolved'
        and private.duo_visible(mine.id, theirs.id)
    )
$$;

comment on function public.can_see_person is
'True when the caller may see p_person''s approved photos. Used by the photos and storage read policies.';

revoke all on function public.can_see_person(uuid) from public, anon;
grant execute on function public.can_see_person(uuid) to authenticated;

create policy photos_read on public.photos
for select to authenticated
using (
  user_id = (select auth.uid())
  or (status = 'approved' and public.can_see_person(user_id))
);

-- True when the caller may read the file at p_path in the photos bucket.
create function public.photo_path_visible(p_path text) returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.photos as p
    where p.path = p_path and p.status = 'approved' and public.can_see_person(p.user_id)
  )
$$;

revoke all on function public.photo_path_visible(text) from public, anon;
grant execute on function public.photo_path_visible(text) to authenticated;

-- ---------------------------------------------------------------------------
-- Storage: one private bucket, 5 MB, JPEG or WebP only. Each person writes and deletes only in their own folder.
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 5242880, array['image/jpeg', 'image/webp']);

create policy photos_upload_own_folder on storage.objects
for insert to authenticated
with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy photos_read_own_or_visible on storage.objects
for select to authenticated
using (
  bucket_id = 'photos'
  and ((storage.foldername(name))[1] = (select auth.uid())::text or public.photo_path_visible(name))
);

create policy photos_delete_own_folder on storage.objects
for delete to authenticated
using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- ===========================================================================
-- add_photo(path): registers a file the caller just uploaded into their own folder, in the first free slot.
-- ===========================================================================
create function public.add_photo(p_path text) returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $$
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
  from generate_series(1, 3) as slot
  where not exists (select 1 from public.photos where user_id = v_uid and position = slot);
  if v_position is null then
    raise exception 'too many photos' using errcode = '23514';
  end if;

  insert into public.photos (user_id, path, position) values (v_uid, p_path, v_position) returning id into v_id;
  return v_id;
end;
$$;

comment on function public.add_photo is
'Registers an uploaded file as one of the caller''s photos, pending review. 3 photos at most, 20 uploads a day.';

-- ===========================================================================
-- remove_photo(id): the owner removes a photo; the rest close up. Returns the file path for the app to delete.
-- ===========================================================================
create function public.remove_photo(p_photo_id uuid) returns text
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_path text;
begin
  delete from public.photos where id = p_photo_id and user_id = v_uid returning path into v_path;
  if v_path is null then
    raise exception 'photo not found' using errcode = '42501';
  end if;

  update public.photos as p set position = ranked.slot
  from (
    select id, row_number() over (order by position)::int as slot from public.photos where user_id = v_uid
  ) as ranked
  where p.id = ranked.id and p.position <> ranked.slot;

  return v_path;
end;
$$;

-- ===========================================================================
-- reorder_photos(ids): the owner puts all of their photos in a new order (first = main photo).
-- ===========================================================================
create function public.reorder_photos(p_photo_ids uuid[]) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
begin
  if p_photo_ids is null
    or cardinality(p_photo_ids) <> (select count(*) from public.photos where user_id = v_uid)
    or cardinality(p_photo_ids) <> (select count(distinct x) from unnest(p_photo_ids) as x)
    or exists (
      select 1 from unnest(p_photo_ids) as x
      where not exists (select 1 from public.photos where id = x and user_id = v_uid)
    ) then
    raise exception 'invalid photo order' using errcode = '22023';
  end if;

  update public.photos as p set position = o.slot
  from unnest(p_photo_ids) with ordinality as o (id, slot)
  where p.id = o.id;
end;
$$;

revoke all on function public.add_photo(text) from public, anon;
revoke all on function public.remove_photo(uuid) from public, anon;
revoke all on function public.reorder_photos(uuid[]) from public, anon;
grant execute on function public.add_photo(text) to authenticated;
grant execute on function public.remove_photo(uuid) to authenticated;
grant execute on function public.reorder_photos(uuid[]) to authenticated;

-- ===========================================================================
-- private.review_photo(id, approve): staff decision, run from SQL until automated moderation exists.
-- ===========================================================================
create function private.review_photo(p_photo_id uuid, p_approve boolean) returns void
language plpgsql
volatile
set search_path = ''
as $$
begin
  update public.photos
  set status = case when p_approve then 'approved' else 'rejected' end::public.photo_status, reviewed_at = now()
  where id = p_photo_id;
  if not found then
    raise exception 'photo not found' using errcode = '22023';
  end if;
end;
$$;

revoke all on function private.review_photo(uuid, boolean) from public, anon, authenticated;

-- ===========================================================================
-- Discover: a duo appears only when both people have an approved photo (DD-TDD-001 section 9, step 5).
-- duo_visible is unchanged apart from that check; face detection comes with automated moderation.
-- ===========================================================================
create function private.has_approved_photo(p_user uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (select 1 from public.photos where user_id = p_user and status = 'approved')
$$;

revoke all on function private.has_approved_photo(uuid) from public, anon, authenticated;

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
      and private.has_approved_photo(do_.member_a)
      and private.has_approved_photo(do_.member_b)
      and not private.duos_blocked(dm.id, do_.id)
      and private.duos_compatible(dm.id, do_.id)
    from public.duos as dm, public.duos as do_
    where dm.id = mine and do_.id = other
  ), false)
$$;

-- ===========================================================================
-- Account deletion: unchanged, except the person's photos stop being visible at once. Their files are removed
-- by the app before it calls this; any file left behind is unreadable, because no photos row points at it.
-- ===========================================================================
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
  update public.messages set deleted_at = now() where sender_id = v_uid and deleted_at is null;
  delete from private.profile_sensitive where user_id = v_uid;
  update public.profiles set deleted_at = now(), updated_at = now() where id = v_uid;

  delete from auth.sessions where user_id = v_uid;
  update auth.users set banned_until = now() + interval '100 years' where id = v_uid;

  insert into private.account_deletions (user_id) values (v_uid);
  insert into private.audit_log (actor, action, subject) values (v_uid, 'account_deletion_requested', v_uid);
end;
$$;

-- ===========================================================================
-- discover_duos: members now carry their main approved photo's path, for the app to sign.
-- ===========================================================================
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
            where ph.user_id = p.id and ph.status = 'approved'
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
