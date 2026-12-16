-- Moderation, part 1: working through reports (DD-TDD-001 sections 9 and 11: T-03, T-05, T-09, T-13).
--
-- Reports were only stored. This adds what happens next: staff functions to close a report, hide, suspend or
-- restore someone and keep evidence; automatic hiding after an under-18 report or 3 different reporters; and a
-- fix so the file behind a reviewed photo can't be swapped.
--
-- Staff functions live in `private` and are granted to nobody: they are run as the database owner from the
-- Supabase SQL editor (docs/moderation.md). Every one of them writes to private.audit_log.

-- ---------------------------------------------------------------------------
-- audit_log: the new actions, and a free-form detail (ids and staff notes, never message text or profile data).
-- ---------------------------------------------------------------------------
alter table private.audit_log add column details jsonb;
alter table private.audit_log drop constraint audit_log_action_check;
alter table private.audit_log add constraint audit_log_action_check check (action in (
  'account_deletion_requested', 'account_erased',
  'report_closed', 'person_hidden', 'person_suspended', 'person_restored',
  'photo_approved', 'photo_rejected', 'evidence_kept', 'evidence_purged'
));

-- ---------------------------------------------------------------------------
-- reports: an under-18 reason, and how a closed report ended.
-- ---------------------------------------------------------------------------
alter table private.reports drop constraint reports_reason_check;
alter table private.reports add constraint reports_reason_check
check (reason in ('underage', 'fake_profile', 'harassment', 'inappropriate', 'safety', 'other'));

alter table private.reports add column outcome text check (outcome in ('dismissed', 'action_taken'));
alter table private.reports add constraint reports_outcome_when_closed check (outcome is null or status = 'closed');

-- ---------------------------------------------------------------------------
-- private.account_holds: people kept out of the app's matching, or out of the app.
--   hidden:    their duos leave Discover, both ways, and can't match. They can still use the app.
--   suspended: also signed out, unable to sign in, and their matches have ended.
-- ---------------------------------------------------------------------------
create table private.account_holds (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  kind text not null check (kind in ('hidden', 'suspended')),
  -- True when reports hid them, not a staff decision. Only these lift by themselves when reports are dismissed.
  automatic boolean not null default false,
  created_at timestamptz not null default now(),
  check (not automatic or kind = 'hidden')
);

comment on table private.account_holds is
'People hidden or suspended by moderation. Written by private staff functions and by report(); never shown.';

alter table private.account_holds enable row level security;
alter table private.account_holds force row level security;
revoke all on private.account_holds from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- private.evidence: a copy of what we hold about someone, for reports we must preserve (18 U.S.C. 2258A(h)).
-- user_id has no foreign key, so the copy outlives an erased account. Deleted when it expires.
-- ---------------------------------------------------------------------------
create table private.evidence (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  snapshot jsonb not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  check (expires_at > created_at)
);

comment on table private.evidence is
'Preserved copies of an account for legal reports. Written by private.keep_evidence(); purged after expires_at.';

create index evidence_user_idx on private.evidence (user_id);
create index evidence_expires_idx on private.evidence (expires_at);

alter table private.evidence enable row level security;
alter table private.evidence force row level security;
revoke all on private.evidence from public, anon, authenticated;

-- ===========================================================================
-- Hidden people leave Discover
-- ===========================================================================

-- Everything that decides whether two duos may see each other, apart from holds. This was duo_visible().
create function private.duo_eligible(mine uuid, other uuid) returns boolean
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

-- Nobody in either duo is hidden or suspended. Both ways, so a person under review can't like anyone either.
create or replace function private.duo_visible(mine uuid, other uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select private.duo_eligible(mine, other)
    and not exists (
      select 1
      from public.duos as d
      join private.account_holds as h on h.user_id in (d.member_a, d.member_b)
      where d.id in (mine, other)
    )
$$;

-- Unchanged, except that it ignores holds: someone who saw a duo before it was hidden can still report it.
create or replace function private.duo_known_to(p_uid uuid, p_duo uuid) returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1 from public.duos as mine
    where p_uid in (mine.member_a, mine.member_b) and mine.status <> 'dissolved' and mine.id <> p_duo
      and (
        private.duo_eligible(mine.id, p_duo)
        or exists (
          select 1 from public.matches as m
          where (m.duo_low, m.duo_high) = (least(mine.id, p_duo), greatest(mine.id, p_duo))
        )
      )
  )
$$;

revoke all on function private.duo_eligible(uuid, uuid) from public, anon, authenticated;

-- A suspended person's access token works until it expires (up to an hour). Everything that writes or searches goes
-- through this check, so it refuses them at once; their chats are already gone because their matches ended.
create or replace function private.require_profile() returns uuid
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
  if exists (select 1 from private.account_holds where user_id = v_uid and kind = 'suspended') then
    raise exception 'account suspended' using errcode = '42501';
  end if;
  return v_uid;
end;
$$;

-- ===========================================================================
-- Reports hide people automatically
-- ===========================================================================

-- The people a report is about: both members for a duo, otherwise the one person.
create function private.report_people(p_report_id uuid) returns setof uuid
language sql
stable
set search_path = ''
as $$
  select r.target_user from private.reports as r where r.id = p_report_id and r.target_user is not null
  union
  select unnest(array[d.member_a, d.member_b])
  from private.reports as r
  join public.duos as d on d.id = r.target_duo
  where r.id = p_report_id
$$;

-- Reports about one person, whether they or one of their duos was reported.
create function private.reports_about(p_user uuid) returns setof private.reports
language sql
stable
set search_path = ''
as $$
  select r.* from private.reports as r
  where r.target_user = p_user
    or r.target_duo in (select d.id from public.duos as d where p_user in (d.member_a, d.member_b))
$$;

-- Hides everyone a new report is about if they now have an open under-18 report, or open reports from 3 different
-- people. A reporter whose earlier report about the same person was dismissed doesn't count, so nobody can keep
-- someone hidden by reporting them again; those reports still reach the queue.
create function private.hide_if_reported_enough(p_report_id uuid) returns void
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_person uuid;
  v_hide boolean;
begin
  for v_person in select id from private.report_people(p_report_id) as id order by id loop
    -- One at a time per person, so two reports at the same moment can't both miss the third.
    perform pg_advisory_xact_lock(hashtextextended('reports:' || v_person::text, 0));

    select coalesce(bool_or(r.reason = 'underage'), false) or count(distinct r.reporter) >= 3 into v_hide
    from private.reports_about(v_person) as r
    where r.status <> 'closed' and r.reporter is not null
      and not exists (
        select 1 from private.reports_about(v_person) as old
        where old.reporter = r.reporter and old.outcome = 'dismissed'
      );

    if v_hide then
      insert into private.account_holds (user_id, kind, automatic) values (v_person, 'hidden', true)
      on conflict (user_id) do nothing;
      if found then
        insert into private.audit_log (action, subject, details)
        values ('person_hidden', v_person, jsonb_build_object('automatic', true, 'report', p_report_id));
      end if;
    end if;
  end loop;
end;
$$;

revoke all on function private.report_people(uuid) from public, anon, authenticated;
revoke all on function private.reports_about(uuid) from public, anon, authenticated;
revoke all on function private.hide_if_reported_enough(uuid) from public, anon, authenticated;

-- report(): unchanged, except for the under-18 reason and the automatic hide.
create or replace function public.report(
  p_target_type text, p_target_id text, p_reason text, p_details text default null, p_block boolean default false
) returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_details text := nullif(btrim(p_details), '');
  v_duo public.duos;
  v_user uuid;
  v_message public.messages;
  v_match uuid;
  v_id uuid;
begin
  if p_reason is null
    or p_reason not in ('underage', 'fake_profile', 'harassment', 'inappropriate', 'safety', 'other') then
    raise exception 'unknown reason' using errcode = '22023';
  end if;
  if char_length(v_details) > 1000 then
    raise exception 'details must be 1,000 characters or fewer' using errcode = '22023';
  end if;
  if p_target_id is null or p_target_type is null then
    raise exception 'nothing to report' using errcode = '22023';
  end if;

  if p_target_type = 'duo' then
    if p_target_id !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
      raise exception 'duo not found' using errcode = '22023';
    end if;
    select * into v_duo from public.duos where id = p_target_id::uuid;
    if not found or not private.duo_known_to(v_uid, v_duo.id) then
      raise exception 'duo not found' using errcode = '22023';
    end if;
    select m.id into v_match from public.matches as m
    where v_duo.id in (m.duo_low, m.duo_high)
      and exists (
        select 1 from public.duos as mine
        where mine.id in (m.duo_low, m.duo_high) and mine.id <> v_duo.id and v_uid in (mine.member_a, mine.member_b)
      )
    order by m.created_at desc
    limit 1;

  elsif p_target_type = 'person' then
    if p_target_id !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
      raise exception 'person not found' using errcode = '22023';
    end if;
    v_user := p_target_id::uuid;
    if v_user = v_uid or not (
      v_user in (select public.my_connection_ids())
      or exists (
        select 1 from public.duos as d
        where v_user in (d.member_a, d.member_b) and d.status <> 'dissolved' and private.duo_known_to(v_uid, d.id)
      )
    ) then
      raise exception 'person not found' using errcode = '22023';
    end if;
    v_match := private.shared_match(v_uid, v_user);

  elsif p_target_type = 'message' then
    if p_target_id !~ '^[0-9]{1,18}$' then
      raise exception 'message not found' using errcode = '22023';
    end if;
    select msg.* into v_message from public.messages as msg
    where msg.id = p_target_id::bigint
      and msg.deleted_at is null
      and exists (
        select 1 from public.matches as m, public.duos as mine
        where m.id = msg.match_id and mine.id in (m.duo_low, m.duo_high)
          and v_uid in (mine.member_a, mine.member_b) and mine.status <> 'dissolved'
      );
    if not found or v_message.sender_id = v_uid then
      raise exception 'message not found' using errcode = '22023';
    end if;
    v_user := v_message.sender_id;
    v_match := v_message.match_id;

  else
    raise exception 'unknown report type' using errcode = '22023';
  end if;

  begin
    perform private.take_rate_limit(v_uid, 'reports', interval '1 day', 10);
  exception when sqlstate '54000' then
    raise exception 'too many reports today' using errcode = '54000';
  end;

  insert into private.reports (
    reporter, target_type, target_duo, target_user, target_message, message_body, match_id, reason, details, blocked
  ) values (
    v_uid, p_target_type, v_duo.id, v_user, v_message.id, v_message.body, v_match, p_reason, v_details,
    coalesce(p_block, false)
  )
  returning id into v_id;

  perform private.hide_if_reported_enough(v_id);

  if coalesce(p_block, false) then
    if p_target_type = 'duo' then
      perform public.block_user(v_duo.member_a);
      perform public.block_user(v_duo.member_b);
    else
      perform public.block_user(v_user);
    end if;
  end if;

  return v_id;
end;
$$;

-- ===========================================================================
-- Staff functions
-- ===========================================================================

-- Ends a hold. Duos that liked each other while one was hidden never got their match, so try those again.
create function private.lift_hold(p_user uuid, p_details jsonb) returns void
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_like uuid;
begin
  delete from private.account_holds where user_id = p_user;
  if not found then
    return;
  end if;
  insert into private.audit_log (action, subject, details) values ('person_restored', p_user, p_details);

  for v_like in
    select l.id from public.duo_likes as l
    join public.duos as d on d.id = l.from_duo
    where l.status = 'active' and p_user in (d.member_a, d.member_b)
    order by l.id
  loop
    perform private.try_match(v_like);
  end loop;
end;
$$;

create function private.require_person(p_user uuid) returns void
language plpgsql
stable
set search_path = ''
as $$
begin
  if not exists (select 1 from public.profiles where id = p_user) then
    raise exception 'person not found' using errcode = '22023';
  end if;
end;
$$;

-- hide_person(user, note): out of Discover until restored. A staff hide doesn't lift by itself.
create function private.hide_person(p_user uuid, p_note text default null) returns void
language plpgsql
volatile
set search_path = ''
as $$
begin
  perform private.require_person(p_user);
  if exists (select 1 from private.account_holds where user_id = p_user and kind = 'suspended') then
    raise exception 'already suspended' using errcode = '22023';
  end if;
  insert into private.account_holds (user_id, kind) values (p_user, 'hidden')
  on conflict (user_id) do update set automatic = false;
  insert into private.audit_log (action, subject, details)
  values ('person_hidden', p_user, jsonb_build_object('note', p_note));
end;
$$;

-- suspend_person(user, note): hidden, signed out and banned; their matches end and their open likes and invites
-- stop. Their duos stay, hidden, so restoring them brings the duos back (the ended matches don't come back).
create function private.suspend_person(p_user uuid, p_note text default null) returns void
language plpgsql
volatile
set search_path = ''
as $$
begin
  perform private.require_person(p_user);
  insert into private.account_holds (user_id, kind) values (p_user, 'suspended')
  on conflict (user_id) do update set kind = 'suspended', automatic = false;

  update public.matches as m set status = 'ended', ended_at = now()
  where m.status = 'active'
    and exists (
      select 1 from public.duos as d where d.id in (m.duo_low, m.duo_high) and p_user in (d.member_a, d.member_b)
    );
  update public.duo_likes as l set status = 'expired', decided_at = now()
  where l.status in ('pending_veto', 'active')
    and exists (
      select 1 from public.duos as d where d.id in (l.from_duo, l.to_duo) and p_user in (d.member_a, d.member_b)
    );
  delete from public.duo_invites where inviter = p_user and used_at is null;
  delete from private.device_tokens where user_id = p_user;

  delete from auth.sessions where user_id = p_user;
  -- A finite time: the auth server cannot read 'infinity'.
  update auth.users set banned_until = now() + interval '100 years' where id = p_user;

  insert into private.audit_log (action, subject, details)
  values ('person_suspended', p_user, jsonb_build_object('note', p_note));
end;
$$;

-- restore_person(user, note): undoes a hide or a suspension.
create function private.restore_person(p_user uuid, p_note text default null) returns void
language plpgsql
volatile
set search_path = ''
as $$
begin
  if not exists (select 1 from private.account_holds where user_id = p_user) then
    raise exception 'person is not hidden or suspended' using errcode = '22023';
  end if;
  -- Someone who deleted their account stays banned.
  update auth.users set banned_until = null
  where id = p_user
    and exists (select 1 from private.account_holds where user_id = p_user and kind = 'suspended')
    and exists (select 1 from public.profiles where id = p_user and deleted_at is null);
  perform private.lift_hold(p_user, jsonb_build_object('note', p_note));
end;
$$;

-- close_report(report, outcome, note). Dismissing the last open report about someone also lifts an automatic
-- hide. 'action_taken' leaves holds as they are: hide, suspend or restore the person separately.
create function private.close_report(p_report_id uuid, p_outcome text, p_note text default null) returns void
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_person uuid;
begin
  if p_outcome is null or p_outcome not in ('dismissed', 'action_taken') then
    raise exception 'outcome must be dismissed or action_taken' using errcode = '22023';
  end if;
  update private.reports set status = 'closed', closed_at = now(), outcome = p_outcome
  where id = p_report_id and status <> 'closed';
  if not found then
    raise exception 'open report not found' using errcode = '22023';
  end if;
  insert into private.audit_log (action, subject, details)
  values ('report_closed', p_report_id, jsonb_build_object('outcome', p_outcome, 'note', p_note));

  if p_outcome = 'dismissed' then
    for v_person in select id from private.report_people(p_report_id) as id order by id loop
      perform pg_advisory_xact_lock(hashtextextended('reports:' || v_person::text, 0));
      if exists (select 1 from private.account_holds where user_id = v_person and automatic)
        and not exists (select 1 from private.reports_about(v_person) as r where r.status <> 'closed') then
        perform private.lift_hold(v_person, jsonb_build_object('automatic', true, 'report', p_report_id));
      end if;
    end loop;
  end if;
end;
$$;

-- review_photo(photo, approve): unchanged, except that the decision is logged.
create or replace function private.review_photo(p_photo_id uuid, p_approve boolean) returns void
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_owner uuid;
begin
  if p_approve is null then
    raise exception 'approve must be true or false' using errcode = '22023';
  end if;
  update public.photos
  set status = case when p_approve then 'approved' else 'rejected' end::public.photo_status, reviewed_at = now()
  where id = p_photo_id
  returning user_id into v_owner;
  if not found then
    raise exception 'photo not found' using errcode = '22023';
  end if;
  insert into private.audit_log (action, subject, details)
  values (
    case when p_approve then 'photo_approved' else 'photo_rejected' end, v_owner,
    jsonb_build_object('photo', p_photo_id)
  );
end;
$$;

-- keep_evidence(user, note): copies everything we hold about someone for a year and stops them deleting their
-- photo files. Run it before suspending them or rejecting photos, and before filing the CyberTipline report.
create function private.keep_evidence(p_user uuid, p_note text default null) returns uuid
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_id uuid;
begin
  perform private.require_person(p_user);
  insert into private.evidence (user_id, expires_at, snapshot)
  select p_user, now() + interval '1 year', jsonb_build_object(
    'account', (
      select jsonb_build_object('email', u.email, 'phone', u.phone, 'created_at', u.created_at,
        'last_sign_in_at', u.last_sign_in_at)
      from auth.users as u where u.id = p_user
    ),
    'sessions', (
      select jsonb_agg(jsonb_build_object('ip', s.ip, 'user_agent', s.user_agent, 'created_at', s.created_at,
        'updated_at', s.updated_at) order by s.created_at)
      from auth.sessions as s where s.user_id = p_user
    ),
    'profile', (select to_jsonb(p) from public.profiles as p where p.id = p_user),
    'sensitive', (
      select to_jsonb(s) - 'location' || jsonb_build_object('location', extensions.st_astext(s.location))
      from private.profile_sensitive as s where s.user_id = p_user
    ),
    'photos', (select jsonb_agg(to_jsonb(ph) order by ph.position) from public.photos as ph where ph.user_id = p_user),
    'duos', (select jsonb_agg(to_jsonb(d)) from public.duos as d where p_user in (d.member_a, d.member_b)),
    -- Whole chats, not only their own messages: the law asks for the context too.
    'messages', (
      select jsonb_agg(to_jsonb(msg) order by msg.id) from public.messages as msg
      where exists (
        select 1 from public.matches as m, public.duos as d
        where m.id = msg.match_id and d.id in (m.duo_low, m.duo_high) and p_user in (d.member_a, d.member_b)
      )
    ),
    'reports', (select jsonb_agg(to_jsonb(r) order by r.created_at) from private.reports_about(p_user) as r)
  )
  returning id into v_id;
  insert into private.audit_log (action, subject, details)
  values ('evidence_kept', p_user, jsonb_build_object('evidence', v_id, 'note', p_note));
  return v_id;
end;
$$;

create function private.purge_evidence(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_count int;
begin
  with gone as (
    delete from private.evidence where expires_at <= p_now returning id, user_id
  ), logged as (
    insert into private.audit_log (action, subject, details)
    select 'evidence_purged', user_id, jsonb_build_object('evidence', id) from gone
    returning 1
  )
  select count(*)::int into v_count from logged;
  return v_count;
end;
$$;

select cron.schedule('purge-evidence', '53 4 * * *', 'select private.purge_evidence()');

revoke all on function private.lift_hold(uuid, jsonb) from public, anon, authenticated;
revoke all on function private.require_person(uuid) from public, anon, authenticated;
revoke all on function private.hide_person(uuid, text) from public, anon, authenticated;
revoke all on function private.suspend_person(uuid, text) from public, anon, authenticated;
revoke all on function private.restore_person(uuid, text) from public, anon, authenticated;
revoke all on function private.close_report(uuid, text, text) from public, anon, authenticated;
revoke all on function private.keep_evidence(uuid, text) from public, anon, authenticated;
revoke all on function private.purge_evidence(timestamptz) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- private.report_queue: open reports, the most urgent first, with what a reviewer needs to decide.
-- ---------------------------------------------------------------------------
create view private.report_queue as
select
  r.id as report_id,
  r.reason in ('underage', 'safety') as urgent,
  r.reason,
  r.target_type,
  r.details,
  r.message_body,
  r.created_at,
  (
    select jsonb_agg(
      jsonb_build_object(
        'user_id', p.id,
        'first_name', p.first_name,
        'age', private.age_of(p.id),
        'bio', p.bio,
        'hold', (select h.kind from private.account_holds as h where h.user_id = p.id),
        'open_reporters', (
          select count(distinct o.reporter) from private.reports_about(p.id) as o where o.status <> 'closed'
        ),
        'photos', (
          select jsonb_agg(jsonb_build_object('photo_id', ph.id, 'path', ph.path, 'status', ph.status)
            order by ph.position)
          from public.photos as ph where ph.user_id = p.id
        )
      ) order by p.id
    )
    from public.profiles as p
    where p.id in (select private.report_people(r.id))
  ) as people,
  r.reporter,
  r.match_id
from private.reports as r
where r.status <> 'closed'
order by (r.reason = 'underage') desc, (r.reason = 'safety') desc, r.created_at;

comment on view private.report_queue is 'Open reports for staff, most urgent first. No API access.';
revoke all on private.report_queue from public, anon, authenticated;

-- ===========================================================================
-- Photo files can't be swapped, and evidence can't be deleted
-- ===========================================================================

-- A photo's review belongs to its file. Without this, someone could delete the file behind an approved photo and
-- upload a different one at the same path. The path is free again once remove_photo() drops the row.
drop policy photos_upload_own_folder on storage.objects;
create policy photos_upload_own_folder on storage.objects
for insert to authenticated
with check (
  bucket_id = 'photos'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and not exists (select 1 from public.photos as p where p.path = objects.name)
);

-- False while the caller's files are being kept as evidence. Public because the storage policy calls it as the
-- signed-in person; it only answers about the caller.
create function public.can_delete_my_files() returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select not exists (
    select 1 from private.evidence where user_id = (select auth.uid()) and expires_at > now()
  )
$$;

revoke all on function public.can_delete_my_files() from public, anon;
grant execute on function public.can_delete_my_files() to authenticated;

drop policy photos_delete_own_folder on storage.objects;
create policy photos_delete_own_folder on storage.objects
for delete to authenticated
using (
  bucket_id = 'photos'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and (select public.can_delete_my_files())
);
