-- Slice 9: delete my account and download my data (DD-TDD-001 section 12, FR-11, NFR-08).
--
-- request_account_deletion() takes effect at once: the person disappears everywhere, their duos dissolve
-- (partners keep their colors), their sensitive data is deleted and they are signed out and banned.
-- private.erase_deleted_accounts() runs nightly and erases what is left, including their email and sign-in
-- identities, well inside the 30-day limit. export_my_data() returns everything we hold about the caller.

-- ---------------------------------------------------------------------------
-- private.audit_log: security-relevant events. Append-only.
-- actor and subject carry no foreign key, so the trail outlives an erased account.
-- ---------------------------------------------------------------------------
create table private.audit_log (
  id bigint generated always as identity primary key,
  actor uuid,
  action text not null check (action in ('account_deletion_requested', 'account_erased')),
  subject uuid,
  created_at timestamptz not null default now()
);

comment on table private.audit_log is
'Security-relevant events (DD-TDD-001 T-09). Append-only: updates and deletes are refused by a trigger.';

create index audit_log_subject_idx on private.audit_log (subject);

alter table private.audit_log enable row level security;
alter table private.audit_log force row level security;
revoke all on private.audit_log from public, anon, authenticated;

create function private.audit_log_append_only() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'audit_log is append-only' using errcode = '42501';
end;
$$;

revoke all on function private.audit_log_append_only() from public, anon, authenticated;

create trigger audit_log_append_only
before update or delete on private.audit_log
for each row execute function private.audit_log_append_only();

-- ---------------------------------------------------------------------------
-- private.account_deletions: the queue the nightly erase job works through.
-- ---------------------------------------------------------------------------
create table private.account_deletions (
  user_id uuid primary key references public.profiles (id),
  requested_at timestamptz not null default now(),
  erased_at timestamptz,
  check (erased_at is null or erased_at >= requested_at)
);

comment on table private.account_deletions is
'Accounts whose owner asked for deletion; erased_at is set when private.erase_deleted_accounts() finishes.';

create index account_deletions_pending_idx on private.account_deletions (requested_at) where erased_at is null;

alter table private.account_deletions enable row level security;
alter table private.account_deletions force row level security;
revoke all on private.account_deletions from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- private.recently_signed_in(): true when the caller's session proved who they are within p_window.
-- Supabase puts each sign-in method and its time in the JWT's amr claim; refreshing a session keeps the
-- original time, so an old session cannot pass by refreshing.
-- ---------------------------------------------------------------------------
create function private.recently_signed_in(p_window interval default interval '10 minutes') returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(
    (
      select max((entry ->> 'timestamp')::bigint)
      from jsonb_array_elements(
        case when jsonb_typeof(auth.jwt() -> 'amr') = 'array' then auth.jwt() -> 'amr' else '[]'::jsonb end
      ) as entry
      where entry ->> 'timestamp' ~ '^[0-9]{1,12}$'
    ) >= extract(epoch from now() - p_window),
    false
  );
$$;

revoke all on function private.recently_signed_in(interval) from public, anon, authenticated;

-- ===========================================================================
-- request_account_deletion(): the signed-in person deletes their own account.
-- ===========================================================================
create function public.request_account_deletion() returns void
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

  -- Every duo they are in dissolves: its matches end and its open likes expire. Partners keep their colors.
  for v_duo in
    select id from public.duos
    where v_uid in (member_a, member_b) and status <> 'dissolved'
    order by id
    for update
  loop
    perform private.dissolve_duo(v_duo, v_uid);
  end loop;

  -- Open invites stop working.
  delete from public.duo_invites where inviter = v_uid and used_at is null;

  -- Their messages are hidden from everyone now and deleted by the nightly job.
  update public.messages set deleted_at = now() where sender_id = v_uid and deleted_at is null;

  -- Birthdate, orientation, location and verification go at once.
  delete from private.profile_sensitive where user_id = v_uid;

  update public.profiles set deleted_at = now(), updated_at = now() where id = v_uid;

  -- Signed out everywhere and unable to sign back in to this account. The ban is a finite time because the auth
  -- server cannot read 'infinity' and fails every lookup of the user.
  delete from auth.sessions where user_id = v_uid;
  update auth.users set banned_until = now() + interval '100 years' where id = v_uid;

  insert into private.account_deletions (user_id) values (v_uid);
  insert into private.audit_log (actor, action, subject) values (v_uid, 'account_deletion_requested', v_uid);
end;
$$;

comment on function public.request_account_deletion is
'Deletes the caller''s account. Needs a sign-in within the last 10 minutes. Takes effect at once; '
'private.erase_deleted_accounts() erases the rest overnight.';

revoke all on function public.request_account_deletion() from public, anon;
grant execute on function public.request_account_deletion() to authenticated;

-- ===========================================================================
-- private.erase_deleted_accounts(): nightly. Leaves a placeholder profile with no personal data, because
-- dissolved duos and ended matches other people were part of still point at it.
-- ===========================================================================
create function private.erase_deleted_accounts(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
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
$$;

revoke all on function private.erase_deleted_accounts(timestamptz) from public, anon, authenticated;

select cron.schedule('erase-deleted-accounts', '41 3 * * *', 'select private.erase_deleted_accounts()');

-- ===========================================================================
-- export_my_data(): everything we hold about the caller, as one JSON document. 3 a day.
-- Other people appear only by first name, never by id.
-- ===========================================================================
create function public.export_my_data() returns jsonb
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

comment on function public.export_my_data is
'Everything stored about the caller as one JSON document (DD-TDD-001 section 12). Limited to 3 a day.';

revoke all on function public.export_my_data() from public, anon;
grant execute on function public.export_my_data() to authenticated;
