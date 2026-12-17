-- The doubledat.co waitlist, part 1: where signups are stored (docs/waitlist.md; DD-TDD-001 sections 5 and 11:
-- T-15, T-16 and T-17).
--
-- Website visitors have no account and never reach the database. A later Edge Function checks them, then calls
-- join_waitlist with the service role. Being on a dating app's list is private, so join_waitlist returns nothing:
-- its caller can't tell, or tell anyone, whether an address was already on it.

-- ---------------------------------------------------------------------------
-- private.waitlist_cities: the cities the form offers in each state. The same values as
-- website/src/waitlist-locations.ts; website/src/waitlist-database.test.ts fails if they differ.
-- ---------------------------------------------------------------------------
create table private.waitlist_cities (
  state_code text not null check (state_code in ('NY', 'NJ', 'PA')),
  city_code text not null check (city_code ~ '^[a-z_]{1,40}$'),
  primary key (state_code, city_code)
);

comment on table private.waitlist_cities is
'Cities the waitlist form offers. Codes are saved with signups: add codes, never rename them.';

alter table private.waitlist_cities enable row level security;
alter table private.waitlist_cities force row level security;
revoke all on private.waitlist_cities from public, anon, authenticated;

insert into private.waitlist_cities (state_code, city_code) values
  ('NY', 'manhattan'), ('NY', 'brooklyn'), ('NY', 'queens'), ('NY', 'bronx'), ('NY', 'staten_island'),
  ('NY', 'yonkers'), ('NY', 'white_plains'), ('NY', 'buffalo'), ('NY', 'albany'), ('NY', 'rochester'),
  ('NY', 'syracuse'), ('NY', 'other'),
  ('NJ', 'hoboken'), ('NJ', 'jersey_city'), ('NJ', 'newark'), ('NJ', 'elizabeth'), ('NJ', 'montclair'),
  ('NJ', 'morristown'), ('NJ', 'paterson'), ('NJ', 'hackensack'), ('NJ', 'fort_lee'), ('NJ', 'new_brunswick'),
  ('NJ', 'edison'), ('NJ', 'princeton'), ('NJ', 'trenton'), ('NJ', 'cherry_hill'), ('NJ', 'atlantic_city'),
  ('NJ', 'other'),
  ('PA', 'philadelphia'), ('PA', 'pittsburgh'), ('PA', 'allentown'), ('PA', 'bethlehem'), ('PA', 'easton'),
  ('PA', 'harrisburg'), ('PA', 'lancaster'), ('PA', 'reading'), ('PA', 'scranton'), ('PA', 'wilkes_barre'),
  ('PA', 'west_chester'), ('PA', 'king_of_prussia'), ('PA', 'state_college'), ('PA', 'other');

-- ---------------------------------------------------------------------------
-- private.waitlist_notices: exactly what people agreed to, by version. The wording of a version never changes.
-- ---------------------------------------------------------------------------
create table private.waitlist_notices (
  version text primary key check (version ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'),
  adult_text text not null check (char_length(adult_text) between 1 and 500),
  consent_text text not null check (char_length(consent_text) between 1 and 500),
  -- The date on the privacy notice shown with it.
  privacy_updated_on date not null,
  -- New signups may use this version. Turn it off to retire one; with none on, nobody can join.
  accepted boolean not null default false,
  created_at timestamptz not null default now()
);

comment on table private.waitlist_notices is
'Versions of the waitlist''s age and consent wording. Add a row to change the wording; only accepted may be edited.';

alter table private.waitlist_notices enable row level security;
alter table private.waitlist_notices force row level security;
revoke all on private.waitlist_notices from public, anon, authenticated;

create function private.waitlist_notice_is_fixed() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if (new.version, new.adult_text, new.consent_text, new.privacy_updated_on)
    is distinct from (old.version, old.adult_text, old.consent_text, old.privacy_updated_on) then
    raise exception 'a notice version cannot change: add a new one' using errcode = '42501';
  end if;
  return new;
end;
$$;

revoke all on function private.waitlist_notice_is_fixed() from public, anon, authenticated;

create trigger waitlist_notice_is_fixed
before update on private.waitlist_notices
for each row execute function private.waitlist_notice_is_fixed();

-- Not accepted: the privacy notice of this date says the waitlist is closed. The release that opens the waitlist
-- adds an accepted version with its own privacy notice.
insert into private.waitlist_notices (version, adult_text, consent_text, privacy_updated_on) values
  ('2026-12-17', 'I''m 18 or older.', 'Email me when Double Dat launches near me. I can unsubscribe anytime.', '2026-12-16');

-- ---------------------------------------------------------------------------
-- private.waitlist_signups: one row per email address.
--   pending       asked to join; the address isn't confirmed
--   confirmed     may get the launch email
--   unsubscribed  left
--   suppressed    the address bounced or someone reported our email as spam
-- Unsubscribed and suppressed rows keep no email or answers, only the keyed hash and dates.
-- ---------------------------------------------------------------------------
create table private.waitlist_signups (
  id uuid primary key default gen_random_uuid(),
  -- From private.waitlist_email_key. Recognizes an address after the address itself is erased.
  email_key bytea not null unique check (octet_length(email_key) = 32),
  status text not null default 'pending' check (status in ('pending', 'confirmed', 'unsubscribed', 'suppressed')),

  email text check (char_length(email) between 3 and 254 and email ~ '^[^[:space:]@]+@[^[:space:]@.]+(\.[^[:space:]@.]+)+$'),
  state_code text check (state_code in ('NY', 'NJ', 'PA', 'OTHER')),
  city_code text,
  custom_state text check (char_length(custom_state) between 1 and 80 and custom_state !~ '^[[:space:]]|[[:space:]]$|[[:cntrl:]]'),
  custom_city text check (char_length(custom_city) between 1 and 100 and custom_city !~ '^[[:space:]]|[[:space:]]$|[[:cntrl:]]'),
  platform text check (platform in ('ios', 'android', 'both')),
  referral_source text check (referral_source in (
    'tiktok', 'instagram', 'facebook', 'snapchat', 'reddit', 'youtube', 'google', 'friend', 'college', 'event',
    'flyer', 'advertisement', 'other'
  )),

  -- Goes up each time the answers are replaced, so a link can confirm only the answers it was sent for.
  answers_version int not null default 1 check (answers_version >= 1),
  notice_version text not null references private.waitlist_notices (version),
  -- The person said they are 18 or older. Nothing verified it.
  adult_confirmed_at timestamptz not null default now(),
  consented_at timestamptz not null default now(),

  -- The last request we acted on, and how many since the address was last new. Each one leads to one email.
  requested_at timestamptz not null default now(),
  request_count int not null default 1 check (request_count between 1 and 5),
  confirmed_at timestamptz,
  unsubscribed_at timestamptz,
  suppressed_at timestamptz,
  suppression_reason text check (suppression_reason in ('hard_bounce', 'spam_complaint')),
  launch_emailed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  -- "OTHER" has no cities, so any city code with it is refused here too.
  foreign key (state_code, city_code) references private.waitlist_cities (state_code, city_code),
  constraint waitlist_signups_other_state_check check ((state_code = 'OTHER') = (custom_state is not null)),
  constraint waitlist_signups_other_city_check check (
    custom_city is null or coalesce(state_code = 'OTHER', false) or coalesce(city_code = 'other', false)
  ),
  constraint waitlist_signups_kept_check check (
    case when status in ('pending', 'confirmed') then email is not null and state_code is not null
    else num_nonnulls(email, state_code, city_code, custom_state, custom_city, platform, referral_source) = 0 end
  ),
  constraint waitlist_signups_dates_check check (
    (status <> 'pending' or (confirmed_at is null and launch_emailed_at is null))
    and (status <> 'confirmed' or confirmed_at is not null)
    and (status = 'unsubscribed') = (unsubscribed_at is not null)
    and (status = 'suppressed') = (suppressed_at is not null)
    and (status = 'suppressed') = (suppression_reason is not null)
  )
);

comment on table private.waitlist_signups is
'Website waitlist. Only confirmed rows may be emailed about the launch. Written only by the waitlist functions.';

create index waitlist_signups_city_idx on private.waitlist_signups (state_code, city_code);
create index waitlist_signups_notice_idx on private.waitlist_signups (notice_version);
-- The daily purge.
create index waitlist_signups_requested_idx on private.waitlist_signups (status, requested_at);

alter table private.waitlist_signups enable row level security;
alter table private.waitlist_signups force row level security;
revoke all on private.waitlist_signups from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- private.waitlist_consents: what each person agreed to or withdrew, and when. Never edited, only deleted together
-- with the signup. Holds no address or answers.
-- ---------------------------------------------------------------------------
create table private.waitlist_consents (
  id bigint generated always as identity primary key,
  signup_id uuid not null references private.waitlist_signups (id) on delete cascade,
  event text not null check (event in ('given', 'confirmed', 'withdrawn', 'suppressed')),
  answers_version int not null check (answers_version >= 1),
  notice_version text not null references private.waitlist_notices (version),
  created_at timestamptz not null default now()
);

comment on table private.waitlist_consents is 'Consent history of the waitlist. Rows are never edited.';

create index waitlist_consents_signup_idx on private.waitlist_consents (signup_id);
create index waitlist_consents_notice_idx on private.waitlist_consents (notice_version);

alter table private.waitlist_consents enable row level security;
alter table private.waitlist_consents force row level security;
revoke all on private.waitlist_consents from public, anon, authenticated;

create function private.waitlist_consents_never_edited() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'waitlist_consents is never edited' using errcode = '42501';
end;
$$;

revoke all on function private.waitlist_consents_never_edited() from public, anon, authenticated;

create trigger waitlist_consents_never_edited
before update on private.waitlist_consents
for each row execute function private.waitlist_consents_never_edited();

-- ---------------------------------------------------------------------------
-- private.waitlist_email_key(email): the keyed hash that stands for an address. Upper and lower case count as the
-- same; dots and plus tags don't. The key is Vault secret 'waitlist_email_key' (at least 32 characters): without
-- it, a leaked hash can't be matched to an address. Changing the key would make everyone look new.
-- ---------------------------------------------------------------------------
create function private.waitlist_email_key(p_email text) returns bytea
language plpgsql
stable
set search_path = ''
as $$
declare
  v_key text;
begin
  select decrypted_secret into v_key from vault.decrypted_secrets where name = 'waitlist_email_key';
  if v_key is null or char_length(v_key) < 32 then
    raise exception 'waitlist is not set up' using errcode = '55000';
  end if;
  return extensions.hmac(lower(p_email), v_key, 'sha256');
end;
$$;

revoke all on function private.waitlist_email_key(text) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- join_waitlist: saves one signup. For the waitlist Edge Function (service role only).
--   new or unsubscribed   saved as pending
--   pending               the new answers replace the old ones, at most every 10 minutes and 5 times in all
--   confirmed, suppressed nothing changes: someone else typing your address can't change your place
-- Bad input raises 22023 here, before a table check can: those put the whole row, address included, in the logs.
-- ---------------------------------------------------------------------------
create function public.join_waitlist(
  p_email text,
  p_state_code text,
  p_city_code text,
  p_custom_state text,
  p_custom_city text,
  p_platform text,
  p_referral_source text,
  p_adult_confirmed boolean,
  p_email_consent boolean,
  p_consent_version text
) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_edges constant text := '^[[:space:]]+|[[:space:]]+$';
  v_email text := regexp_replace(p_email, v_edges, '', 'g');
  v_custom_state text := nullif(regexp_replace(p_custom_state, v_edges, '', 'g'), '');
  v_custom_city text := nullif(regexp_replace(p_custom_city, v_edges, '', 'g'), '');
  v_key bytea;
  v_signup private.waitlist_signups;
begin
  if v_email is null or char_length(v_email) not between 3 and 254
    or v_email !~ '^[^[:space:]@]+@[^[:space:]@.]+(\.[^[:space:]@.]+)+$' then
    raise exception 'invalid email' using errcode = '22023';
  end if;
  if p_state_code is null or p_state_code not in ('NY', 'NJ', 'PA', 'OTHER') then
    raise exception 'invalid state' using errcode = '22023';
  end if;
  if p_city_code is not null and not exists (
    select 1 from private.waitlist_cities as c where c.state_code = p_state_code and c.city_code = p_city_code
  ) then
    raise exception 'invalid city' using errcode = '22023';
  end if;
  if (p_state_code = 'OTHER') <> (v_custom_state is not null)
    or char_length(v_custom_state) > 80 or v_custom_state ~ '[[:cntrl:]]' then
    raise exception 'invalid custom state' using errcode = '22023';
  end if;
  if v_custom_city is not null and (
    (p_state_code <> 'OTHER' and p_city_code is distinct from 'other')
    or char_length(v_custom_city) > 100 or v_custom_city ~ '[[:cntrl:]]'
  ) then
    raise exception 'invalid custom city' using errcode = '22023';
  end if;
  if p_platform not in ('ios', 'android', 'both') then
    raise exception 'invalid platform' using errcode = '22023';
  end if;
  if p_referral_source not in (
    'tiktok', 'instagram', 'facebook', 'snapchat', 'reddit', 'youtube', 'google', 'friend', 'college', 'event',
    'flyer', 'advertisement', 'other'
  ) then
    raise exception 'invalid referral source' using errcode = '22023';
  end if;
  if p_adult_confirmed is not true or p_email_consent is not true then
    raise exception 'consent is required' using errcode = '22023';
  end if;
  if not exists (
    select 1 from private.waitlist_notices as n where n.version = p_consent_version and n.accepted
  ) then
    raise exception 'invalid consent version' using errcode = '22023';
  end if;

  v_key := private.waitlist_email_key(v_email);
  loop
    -- Two requests at once: the second waits here for the first, then finds its row below.
    insert into private.waitlist_signups (
      email_key, email, state_code, city_code, custom_state, custom_city, platform, referral_source, notice_version
    ) values (
      v_key, v_email, p_state_code, p_city_code, v_custom_state, v_custom_city, p_platform, p_referral_source,
      p_consent_version
    )
    on conflict (email_key) do nothing
    returning * into v_signup;
    exit when found;

    select * into v_signup from private.waitlist_signups as s where s.email_key = v_key for update;
    -- Not found: the purge deleted it in between, so insert again.
    if found then
      if v_signup.status in ('confirmed', 'suppressed') then
        return;
      end if;
      if v_signup.status = 'pending'
        and (v_signup.request_count >= 5 or v_signup.requested_at > now() - interval '10 minutes') then
        return;
      end if;

      update private.waitlist_signups as s
      set status = 'pending',
        email = v_email,
        state_code = p_state_code,
        city_code = p_city_code,
        custom_state = v_custom_state,
        custom_city = v_custom_city,
        platform = p_platform,
        referral_source = p_referral_source,
        answers_version = s.answers_version + 1,
        notice_version = p_consent_version,
        adult_confirmed_at = now(),
        consented_at = now(),
        requested_at = now(),
        request_count = case when s.status = 'pending' then s.request_count + 1 else 1 end,
        confirmed_at = null,
        unsubscribed_at = null,
        launch_emailed_at = null,
        updated_at = now()
      where s.id = v_signup.id
      returning * into v_signup;
      exit;
    end if;
  end loop;

  insert into private.waitlist_consents (signup_id, event, answers_version, notice_version)
  values (v_signup.id, 'given', v_signup.answers_version, v_signup.notice_version);
end;
$$;

comment on function public.join_waitlist is
'For the waitlist Edge Function (service role only): saves a signup. Returns nothing, so it never shows who is on the list.';

revoke all on function public.join_waitlist(text, text, text, text, text, text, text, boolean, boolean, text)
from public, anon, authenticated;
grant execute on function public.join_waitlist(text, text, text, text, text, text, text, boolean, boolean, text)
to service_role;

-- ---------------------------------------------------------------------------
-- Retention. The privacy notice must say the same.
--   pending                     14 days after the last request
--   confirmed                   12 months after joining, or 30 days after the launch email if sooner
--   unsubscribed or suppressed  12 months after that
-- ---------------------------------------------------------------------------
create function private.purge_waitlist(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_count int;
begin
  delete from private.waitlist_signups as s
  where (s.status = 'pending' and s.requested_at <= p_now - interval '14 days')
    or (s.status = 'confirmed' and (
      s.requested_at <= p_now - interval '12 months' or s.launch_emailed_at <= p_now - interval '30 days'
    ))
    or (s.status = 'unsubscribed' and s.unsubscribed_at <= p_now - interval '12 months')
    or (s.status = 'suppressed' and s.suppressed_at <= p_now - interval '12 months');
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke all on function private.purge_waitlist(timestamptz) from public, anon, authenticated;

select cron.schedule('purge-waitlist', '29 4 * * *', 'select private.purge_waitlist()');
