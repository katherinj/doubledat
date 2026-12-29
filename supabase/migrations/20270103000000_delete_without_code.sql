-- Delete my account without an email code, and keep why people leave (DD-TDD-001 sections 10 and 12, FR-11).
--
-- The app asks the person to type "delete" instead, so the server no longer needs a sign-in from the last 10
-- minutes. A reason and a comment are optional and saved without anything that says whose they were.

-- ---------------------------------------------------------------------------
-- private.deletion_feedback: why people delete their accounts. No user id, and only the month, so an answer
-- can't be matched to private.account_deletions or private.audit_log by its time.
-- ---------------------------------------------------------------------------
create table private.deletion_feedback (
  id uuid primary key default gen_random_uuid(),
  reason text check (reason in (
    'met_someone', 'few_duos_nearby', 'not_my_matches', 'not_working', 'privacy_safety', 'taking_a_break', 'other'
  )),
  comment text check (char_length(comment) between 1 and 500),
  month date not null default date_trunc('month', now())::date,
  check (reason is not null or comment is not null)
);

comment on table private.deletion_feedback is
'Why people deleted their accounts. Anonymous: never add a user id or an exact time. Deleted after a year.';

create index deletion_feedback_month_idx on private.deletion_feedback (month);

alter table private.deletion_feedback enable row level security;
alter table private.deletion_feedback force row level security;
revoke all on private.deletion_feedback from public, anon, authenticated;

select cron.schedule('purge-deletion-feedback', '37 4 * * *',
  $cron$delete from private.deletion_feedback where month < now() - interval '1 year'$cron$);

-- ---------------------------------------------------------------------------
-- request_account_deletion(): the same deletion, now with optional feedback. Dropped first because adding
-- arguments would leave two versions; apps that send none keep working.
-- ---------------------------------------------------------------------------
drop function public.request_account_deletion();

create function public.request_account_deletion(p_reason text default null, p_comment text default null) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_duo uuid;
  v_comment text := nullif(btrim(p_comment), '');
begin
  if p_reason is not null and p_reason not in (
    'met_someone', 'few_duos_nearby', 'not_my_matches', 'not_working', 'privacy_safety', 'taking_a_break', 'other'
  ) then
    raise exception 'unknown reason' using errcode = '22023';
  end if;
  if char_length(v_comment) > 500 then
    raise exception 'comment too long' using errcode = '22023';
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
  delete from public.notifications where user_id = v_uid;
  delete from private.device_tokens where user_id = v_uid;
  update public.messages set deleted_at = now() where sender_id = v_uid and deleted_at is null;
  delete from private.profile_sensitive where user_id = v_uid;
  update public.profiles set deleted_at = now(), updated_at = now() where id = v_uid;

  delete from auth.sessions where user_id = v_uid;
  update auth.users set banned_until = now() + interval '100 years' where id = v_uid;

  insert into private.account_deletions (user_id) values (v_uid);
  insert into private.audit_log (actor, action, subject) values (v_uid, 'account_deletion_requested', v_uid);

  if p_reason is not null or v_comment is not null then
    insert into private.deletion_feedback (reason, comment) values (p_reason, v_comment);
  end if;
end;
$$;

comment on function public.request_account_deletion(text, text) is
'Deletes the caller''s account at once; private.erase_deleted_accounts() erases what is left. Saves the optional reason and comment anonymously.';

revoke all on function public.request_account_deletion(text, text) from public, anon;
grant execute on function public.request_account_deletion(text, text) to authenticated;

-- Nothing else asked for a recent sign-in.
drop function private.recently_signed_in(interval);
