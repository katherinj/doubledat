-- Free the email as soon as an account is deleted (DD-TDD-001 sections 10 to 12, threats T-06, T-09 and T-13).
--
-- The old account is banned at once, but it kept its email until the nightly job, so the same person couldn't sign up
-- again that day. Someone who is hidden or under an open report still waits for the nightly job, so they can't come
-- straight back and staff can keep evidence with their email first. Suspended people can't delete their account at all.

-- ---------------------------------------------------------------------------
-- private.release_sign_in(user): removes what ties a sign-in to an account. The account itself stays, banned.
-- ---------------------------------------------------------------------------
create function private.release_sign_in(p_user uuid) returns void
language plpgsql
volatile
set search_path = ''
as $$
begin
  -- Apple and Google sign-ins find the account through its identity, not its email.
  delete from auth.identities where user_id = p_user;
  delete from auth.one_time_tokens where user_id = p_user;
  update auth.users set email = null, phone = null, encrypted_password = '' where id = p_user;
end;
$$;

comment on function private.release_sign_in(uuid) is
'Frees a deleted account''s email, phone and sign-in identities for a new sign-up. Ban the account first.';

revoke all on function private.release_sign_in(uuid) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- request_account_deletion(): also frees the email. Otherwise unchanged.
-- ---------------------------------------------------------------------------
create or replace function public.request_account_deletion(p_reason text default null, p_comment text default null) returns void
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

  -- Free the email for a new sign-up, unless staff may still need it: then the nightly job erases it.
  if not exists (select 1 from private.account_holds where user_id = v_uid)
    and not exists (select 1 from private.reports_about(v_uid) as r where r.status <> 'closed') then
    perform private.release_sign_in(v_uid);
  end if;

  insert into private.account_deletions (user_id) values (v_uid);
  insert into private.audit_log (actor, action, subject) values (v_uid, 'account_deletion_requested', v_uid);

  if p_reason is not null or v_comment is not null then
    insert into private.deletion_feedback (reason, comment) values (p_reason, v_comment);
  end if;
end;
$$;

comment on function public.request_account_deletion(text, text) is
'Deletes the caller''s account at once and frees its email, unless they are hidden or under an open report; '
'private.erase_deleted_accounts() erases what is left. Saves the optional reason and comment anonymously.';
