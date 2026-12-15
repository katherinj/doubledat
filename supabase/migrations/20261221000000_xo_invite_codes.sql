-- Invite codes look like the design: "XO" + 6 digits (XO482913), shown as X and O tiles then the digits.
--
-- * create_invite() makes XO codes. With 1 million of them, a code only has to be unique among open invites, so
--   the table-wide unique constraint on code_hash becomes a plain index.
-- * accept_invite() takes XO codes (and the old 10-character ones until they expire), allows 10 tries an hour,
--   and returns null for a code that matches no invite, so wrong guesses still count.

alter table public.duo_invites drop constraint duo_invites_code_hash_key;
create index duo_invites_code_hash_idx on public.duo_invites (code_hash);

create or replace function public.create_invite()
 RETURNS TABLE(invite_id uuid, code text, expires_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
#variable_conflict use_column
declare
  v_uid uuid := private.require_profile();
  v_code text;
  v_hash bytea;
  v_invite public.duo_invites;
begin
  -- Serialize concurrent calls by the same person so the limits can't be raced.
  perform 1 from public.profiles where id = v_uid for update;

  if private.live_duo_count(v_uid) >= 3 then
    raise exception 'you already have 3 duos' using errcode = '22023';
  end if;
  if (
    select count(*) from public.duo_invites as i
    where i.inviter = v_uid and i.used_at is null and i.expires_at > now()
  ) >= 5 then
    raise exception 'you have too many open invites' using errcode = '22023';
  end if;
  if (
    select count(*) from public.duo_invites as i
    where i.inviter = v_uid and i.created_at > now() - interval '24 hours'
  ) >= 20 then
    raise exception 'daily invite limit reached' using errcode = '22023';
  end if;

  -- "XO" + 6 random digits (DD-UXD-001: the X and O tiles of the brand mark). Codes only need to be unique among
  -- open invites, so pick again while the code belongs to one; the advisory lock keeps two callers from taking the
  -- same code at once.
  for v_try in 1..20 loop
    v_code := 'XO' || lpad(
      ((('x' || encode(extensions.gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0'
    );
    v_hash := extensions.digest(v_code, 'sha256');
    perform pg_advisory_xact_lock(hashtextextended(encode(v_hash, 'hex'), 0));
    exit when not exists (
      select 1 from public.duo_invites as i
      where i.code_hash = v_hash and i.used_at is null and i.expires_at > now()
    );
    v_code := null;
  end loop;
  if v_code is null then
    raise exception 'could not pick an invite code' using errcode = '55000';
  end if;

  insert into public.duo_invites (inviter, code_hash)
  values (v_uid, v_hash)
  returning * into v_invite;

  return query select v_invite.id, v_code, v_invite.expires_at;
end;
$$;

create or replace function public.accept_invite(p_code text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_uid uuid := private.require_profile();
  v_code text := upper(regexp_replace(coalesce(p_code, ''), '[\s-]', '', 'g'));
  v_invite public.duo_invites;
  v_duo_id uuid;
begin
  -- XO + 6 digits; the 10-character codes made before 20261221000000 keep working until they expire.
  if v_code !~ '^(XO[0-9]{6}|[A-HJ-NP-Z2-9]{10})$' then
    raise exception 'invite code is invalid' using errcode = '22023';
  end if;

  -- 10 tries an hour, so codes can't be guessed. A wrong code returns null instead of raising: raising would roll
  -- back this count along with everything else.
  perform private.take_rate_limit(v_uid, 'invite_tries', interval '1 hour', 10);

  -- An open invite first; otherwise the newest with this code, to say it was used or has expired.
  select * into v_invite from public.duo_invites
  where code_hash = extensions.digest(v_code, 'sha256')
  order by (used_at is null and expires_at > now()) desc, created_at desc
  limit 1
  for update;

  if not found
    or not exists (select 1 from public.profiles where id = v_invite.inviter and deleted_at is null) then
    return null;
  end if;
  if v_invite.used_at is not null then
    raise exception 'invite has already been used' using errcode = '22023';
  end if;
  if v_invite.expires_at <= now() then
    raise exception 'invite has expired' using errcode = '22023';
  end if;
  if v_invite.inviter = v_uid then
    raise exception 'you can''t accept your own invite' using errcode = '22023';
  end if;
  -- Same answer as a bad code, so a blocked person can't tell they were blocked.
  if exists (
    select 1 from public.blocks
    where (blocker = v_uid and blocked = v_invite.inviter) or (blocker = v_invite.inviter and blocked = v_uid)
  ) then
    return null;
  end if;

  -- Lock both people in a fixed order so concurrent duo changes can't break the limits.
  perform 1 from public.profiles where id in (v_uid, v_invite.inviter) order by id for update;

  if exists (
    select 1 from public.duos as d
    where d.member_a = least(v_uid, v_invite.inviter)
      and d.member_b = greatest(v_uid, v_invite.inviter)
      and d.status <> 'dissolved'
  ) then
    raise exception 'you two are already a duo' using errcode = '22023';
  end if;
  if private.live_duo_count(v_uid) >= 3 then
    raise exception 'you already have 3 duos' using errcode = '22023';
  end if;
  if private.live_duo_count(v_invite.inviter) >= 3 then
    raise exception 'your friend already has 3 duos' using errcode = '22023';
  end if;

  insert into public.duos (member_a, member_b, invited_by)
  values (least(v_uid, v_invite.inviter), greatest(v_uid, v_invite.inviter), v_invite.inviter)
  returning id into v_duo_id;

  update public.duo_invites
  set used_at = now(), used_by = v_uid, duo_id = v_duo_id
  where id = v_invite.id;

  return v_duo_id;
end;
$$;

comment on function public.accept_invite(text) is
'Joins the inviter in a pending duo. Returns the duo id, or null when the code matches no invite. 10 tries an hour.';
