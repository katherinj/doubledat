-- New choices on the waitlist form (docs/waitlist.md): East Windsor and Hightstown in New Jersey, and 'founders'
-- ("Michelle & Kat") as how someone heard about us. Release this before the website offers them: until then the
-- database refuses signups that use them.

insert into private.waitlist_cities (state_code, city_code) values
  ('NJ', 'east_windsor'), ('NJ', 'hightstown');

-- Every saved source is still allowed, so existing signups pass.
alter table private.waitlist_signups
  drop constraint waitlist_signups_referral_source_check,
  add constraint waitlist_signups_referral_source_check check (referral_source in (
    'founders', 'tiktok', 'instagram', 'facebook', 'snapchat', 'reddit', 'youtube', 'google', 'friend', 'college',
    'event', 'flyer', 'advertisement', 'other'
  ));

-- The same as in 20261228000000_waitlist_foundation.sql, apart from the new source. Replacing it keeps its grants.
create or replace function public.join_waitlist(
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
    'founders', 'tiktok', 'instagram', 'facebook', 'snapchat', 'reddit', 'youtube', 'google', 'friend', 'college',
    'event', 'flyer', 'advertisement', 'other'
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
