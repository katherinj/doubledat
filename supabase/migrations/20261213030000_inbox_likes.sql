-- Slice 6: the Inbox's view of likes (DD-UXD-001 D07).
--
-- Members of a liking duo can read their duo_likes rows, but not the liked duo itself (duos are readable only
-- to their members and to matched duos), so the veto card could not say who the friend liked. my_likes()
-- returns the liked duo's card details alongside each like, and nothing more.

-- my_likes(): likes made by the caller's live duos that are still waiting, newest decisions first.
--   pending_veto: inside the partner's 24-hour veto window
--   active:       past the window (or approved), waiting for the other duo to like back
-- Never returns vetoed or expired likes, likes between duos that already matched, blocked or dissolved duos,
-- or anything about gender, orientation, birthdate or location. Ages are whole years.
create function public.my_likes()
returns table (
  like_id uuid,
  from_duo uuid,
  liked_by uuid,
  status public.like_status,
  veto_deadline timestamptz,
  created_at timestamptz,
  to_duo uuid,
  to_duo_name text,
  to_duo_color text,
  to_duo_members jsonb
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    l.id,
    l.from_duo,
    l.liked_by,
    l.status,
    l.veto_deadline,
    l.created_at,
    d.id,
    d.name,
    d.color,
    (
      select jsonb_agg(
        jsonb_build_object(
          'first_name', p.first_name,
          'age', private.age_of(p.id),
          'pronouns', to_jsonb(p.pronouns)
        ) order by p.first_name, p.id
      )
      from public.profiles as p
      where p.id in (d.member_a, d.member_b)
    )
  from public.duo_likes as l
  join public.duos as d on d.id = l.to_duo
  where l.from_duo in (select public.my_duo_ids())
    and l.status in ('pending_veto', 'active')
    and d.status <> 'dissolved'
    and not private.duos_blocked(l.from_duo, l.to_duo)
    and not exists (
      select 1 from public.matches as m
      where m.duo_low = least(l.from_duo, l.to_duo) and m.duo_high = greatest(l.from_duo, l.to_duo)
    )
  order by (l.status = 'pending_veto') desc, l.veto_deadline asc, l.created_at desc
$$;

comment on function public.my_likes is
'The caller''s duos'' waiting likes with the liked duo''s name, color and members'' first names, ages and pronouns.';

revoke all on function public.my_likes() from public, anon;
grant execute on function public.my_likes() to authenticated;
