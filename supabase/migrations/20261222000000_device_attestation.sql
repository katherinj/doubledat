-- Device attestation (DD-TDD-001 sections 7 and 10; threats T-04 and T-10).
-- The attest-device Edge Function checks a Firebase App Check token (App Attest on iOS, Play Integrity on Android)
-- and records the result here through record_attestation(). While the attestation_required setting is on, a
-- profile can only be created for an account that has passed that check, so a scripted account can sign in but
-- never becomes visible, likes or messages. The setting is off by default (local stacks and simulators); each
-- hosted project turns it on once Firebase App Check is set up for it.

-- ---------------------------------------------------------------------------
-- private.settings: per-project switches, changed only with SQL by the project owner.
-- ---------------------------------------------------------------------------
create table private.settings (
  key text primary key check (key ~ '^[a-z_]{1,60}$'),
  enabled boolean not null,
  updated_at timestamptz not null default now()
);

comment on table private.settings is
'Per-project switches. Same migrations everywhere; each hosted project sets its own values with SQL.';

alter table private.settings enable row level security;
alter table private.settings force row level security;
revoke all on private.settings from public, anon, authenticated;

insert into private.settings (key, enabled) values ('attestation_required', false);

-- Whether a switch is on. A missing key is off.
create function private.setting_on(p_key text) returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce((select s.enabled from private.settings as s where s.key = p_key), false)
$$;

revoke all on function private.setting_on(text) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- private.device_attestations: the latest passed check per account. No personal data: the app ID is the
-- same for everyone on a platform.
-- ---------------------------------------------------------------------------
create table private.device_attestations (
  user_id uuid primary key references auth.users (id) on delete cascade,
  platform text not null check (platform in ('ios', 'android')),
  app_id text not null check (char_length(app_id) between 1 and 200),
  attested_at timestamptz not null default now()
);

comment on table private.device_attestations is
'Accounts that passed a device check (Firebase App Check). Written only by record_attestation().';

alter table private.device_attestations enable row level security;
alter table private.device_attestations force row level security;
revoke all on private.device_attestations from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- record_attestation(user, platform, app_id): called by attest-device (service role) after it has checked the
-- caller's sign-in and App Check token. Never callable from the app.
-- ---------------------------------------------------------------------------
create function public.record_attestation(p_user uuid, p_platform text, p_app_id text) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  if p_user is null or p_platform is null or p_platform not in ('ios', 'android')
    or p_app_id is null or char_length(p_app_id) not between 1 and 200
  then
    raise exception 'invalid attestation' using errcode = '22023';
  end if;
  if not exists (select 1 from auth.users where id = p_user) then
    raise exception 'user not found' using errcode = '42501';
  end if;
  if exists (select 1 from public.profiles where id = p_user and deleted_at is not null) then
    raise exception 'account is being deleted' using errcode = '42501';
  end if;

  perform private.take_rate_limit(p_user, 'attestations', interval '1 hour', 10);

  insert into private.device_attestations (user_id, platform, app_id)
  values (p_user, p_platform, p_app_id)
  on conflict (user_id) do update
  set platform = excluded.platform, app_id = excluded.app_id, attested_at = now();
end;
$$;

revoke all on function public.record_attestation(uuid, text, text) from public, anon, authenticated;
grant execute on function public.record_attestation(uuid, text, text) to service_role;

-- ---------------------------------------------------------------------------
-- The gate: a new profile needs a passed device check while attestation_required is on. Profiles are only
-- inserted by complete_profile(), so this covers every way in. Existing profiles are not affected.
-- ---------------------------------------------------------------------------
create function private.require_attestation() returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- complete_profile() inserts with "on conflict do update", which fires this trigger for an existing profile
  -- too: only a brand-new profile is checked.
  if private.setting_on('attestation_required')
    and not exists (select 1 from public.profiles where id = new.id)
    and not exists (select 1 from private.device_attestations where user_id = new.id)
  then
    raise exception 'device not verified' using errcode = '42501';
  end if;
  return new;
end;
$$;

revoke all on function private.require_attestation() from public, anon, authenticated;

create trigger profiles_require_attestation
before insert on public.profiles
for each row execute function private.require_attestation();

-- Account deletion anonymizes the auth user rather than removing it, so forget the device check here.
create function private.forget_attestation() returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from private.device_attestations where user_id = new.id;
  return null;
end;
$$;

revoke all on function private.forget_attestation() from public, anon, authenticated;

create trigger profiles_forget_attestation
after update of deleted_at on public.profiles
for each row
when (old.deleted_at is null and new.deleted_at is not null)
execute function private.forget_attestation();
