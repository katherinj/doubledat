begin;
create extension if not exists pgtap with schema extensions;

select no_plan();

-- Start empty, with a test key and an accepted notice.
delete from private.waitlist_signups;
delete from vault.secrets where name = 'waitlist_email_key';
update private.waitlist_notices set accepted = false where accepted;
insert into private.waitlist_notices (version, adult_text, consent_text, privacy_updated_on, accepted)
values ('2000-01-01', 'Test age text', 'Test consent text', '2000-01-01', true);

-- A good signup; each test changes only what it is about. Runs as the caller, so role tests mean something.
create function pg_temp.sign_up(
  p_email text default 'friend@example.test',
  p_state text default 'NY',
  p_city text default null,
  p_custom_state text default null,
  p_custom_city text default null,
  p_platform text default null,
  p_referral text default null,
  p_adult boolean default true,
  p_consent boolean default true,
  p_version text default '2000-01-01'
) returns void
language sql
as $$
  select public.join_waitlist(p_email, p_state, p_city, p_custom_state, p_custom_city, p_platform, p_referral, p_adult,
    p_consent, p_version)
$$;

-- What is saved for one address.
create function pg_temp.saved(p_email text default 'friend@example.test') returns setof private.waitlist_signups
language sql
as $$ select * from private.waitlist_signups where email_key = private.waitlist_email_key(p_email) $$;

\set join_fn '''public.join_waitlist(text, text, text, text, text, text, text, boolean, boolean, text)'''

-- ---------------------------------------------------------------------------
-- Access
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = t::regclass),
  t || ' has row level security enabled and forced')
from unnest(array['private.waitlist_cities', 'private.waitlist_notices', 'private.waitlist_signups',
  'private.waitlist_consents']) as t;
select ok(not has_table_privilege(r, t, 'select,insert,update,delete,truncate'), format('%s cannot touch %s', r, t))
from unnest(array['anon', 'authenticated', 'service_role']) as r,
  unnest(array['private.waitlist_cities', 'private.waitlist_notices', 'private.waitlist_signups',
    'private.waitlist_consents']) as t;
select ok(not has_function_privilege(r, f, 'execute'), format('%s cannot run %s', r, f))
from unnest(array['anon', 'authenticated']) as r,
  unnest(array[:join_fn, 'private.waitlist_email_key(text)', 'private.purge_waitlist(timestamptz)']) as f;
select ok(not has_function_privilege('service_role', f, 'execute'), 'service_role cannot run ' || f)
from unnest(array['private.waitlist_email_key(text)', 'private.purge_waitlist(timestamptz)']) as f;

set local role anon;
select throws_ok($$ select pg_temp.sign_up() $$, '42501', null, 'a visitor cannot sign up around the Edge Function');
select throws_ok($$ select * from private.waitlist_signups $$, '42501', null, 'or read the list');
set local role authenticated;
select throws_ok($$ select pg_temp.sign_up() $$, '42501', null, 'nor can someone signed in to the app');
select throws_ok($$ select * from private.waitlist_signups $$, '42501', null, 'who cannot read the list either');
reset role;

-- ---------------------------------------------------------------------------
-- Closed until it is set up
-- ---------------------------------------------------------------------------
select throws_ok($$ select pg_temp.sign_up() $$, '55000', 'waitlist is not set up', 'nobody can join without the hash key');
select vault.create_secret('too short', 'waitlist_email_key');
select throws_ok($$ select pg_temp.sign_up() $$, '55000', 'waitlist is not set up', 'or with a weak one');
delete from vault.secrets where name = 'waitlist_email_key';
select vault.create_secret(repeat('k', 64), 'waitlist_email_key');
select is_empty($$ select 1 from private.waitlist_notices where version = '2026-12-17' and accepted $$,
  'the first notice is not accepted: its privacy notice says the waitlist is closed');

-- ---------------------------------------------------------------------------
-- A new signup
-- ---------------------------------------------------------------------------
set local role service_role;
select lives_ok($$ select pg_temp.sign_up(E' \tFriend+Duo@Example.test ', p_city => 'brooklyn', p_platform => 'ios',
  p_referral => 'friend') $$, 'the Edge Function can save a signup');
reset role;
select results_eq(
  $$ select status, email, state_code, city_code, custom_state, custom_city, platform, referral_source, answers_version,
    request_count, notice_version from pg_temp.saved('friend+duo@example.test') $$,
  $$ values ('pending', 'Friend+Duo@Example.test', 'NY', 'brooklyn', null::text, null::text, 'ios', 'friend', 1, 1,
    '2000-01-01') $$,
  'it is saved trimmed and unconfirmed, with the plus tag kept');
select results_eq(
  $$ select adult_confirmed_at, consented_at, requested_at, confirmed_at from pg_temp.saved('friend+duo@example.test') $$,
  $$ values (now(), now(), now(), null::timestamptz) $$, 'with the server''s times');
select results_eq($$ select event, answers_version, notice_version from private.waitlist_consents $$,
  $$ values ('given', 1, '2000-01-01') $$, 'and the consent is recorded');
select is((select pg_typeof(public.join_waitlist('x@example.test', 'NY', null, null, null, null, null, true, true,
  '2000-01-01'))::text), 'void', 'the caller learns nothing');

select pg_temp.sign_up('friend@example.test');
select pg_temp.sign_up('fri.end@example.test');
select is((select count(*)::int from private.waitlist_signups where email like 'fri%'
  or email like 'Friend%'), 3, 'plus tags and dots make different addresses');
select isnt((select email_key from pg_temp.saved()), extensions.digest('friend@example.test', 'sha256'),
  'the hash cannot be rebuilt from the address alone');

-- ---------------------------------------------------------------------------
-- Answers
-- ---------------------------------------------------------------------------
select throws_ok(format('select pg_temp.sign_up(%L)', e), '22023', 'invalid email', format('refuses the email %L', e))
from unnest(array[null, '', '   ', 'you', 'you@email', '@email.com', 'you@email..com', 'a b@email.com', E'a@email.com\nb',
  'a@b@email.com', repeat('a', 250) || '@b.co']) as e;
select lives_ok($$ select pg_temp.sign_up('josé@exämple.test') $$, 'accepts international addresses');

select throws_ok(format('select pg_temp.sign_up(p_state => %L)', s), '22023', 'invalid state', format('refuses the state %L', s))
from unnest(array[null, '', 'ny', 'CA']) as s;
select throws_ok(format('select pg_temp.sign_up(p_state => %L, p_city => %L, p_custom_state => %L)', s, c, n), '22023',
  'invalid city', format('refuses the city %L in %s', c, s))
from (values ('NY', 'hoboken', null), ('NY', 'Brooklyn', null), ('NJ', '', null), ('OTHER', 'other', 'Ohio')) as v (s, c, n);

select throws_ok(format('select pg_temp.sign_up(p_state => %L, p_custom_state => %L)', s, n), '22023',
  'invalid custom state', format('refuses the state name %L for %s', left(n, 12), s))
from (values ('OTHER', null), ('OTHER', E' \t '), ('OTHER', repeat('a', 81)), ('OTHER', E'Oh\nio'), ('NY', 'Ohio')) as v (s, n);
select throws_ok(format('select pg_temp.sign_up(p_state => %L, p_city => %L, p_custom_state => %L, p_custom_city => %L)',
    s, c, n, t), '22023', 'invalid custom city', format('refuses the city name %L for %s, %L', left(t, 12), s, c))
from (values ('NY', null, null, 'Ithaca'), ('NY', 'queens', null, 'Ithaca'), ('NY', 'other', null, repeat('a', 101)),
  ('OTHER', null, 'Ohio', E'Da\nyton')) as v (s, c, n, t);

select pg_temp.sign_up('away@example.test', 'OTHER', p_custom_state => ' Québec ', p_custom_city => ' L''Île-Perrot ');
select results_eq($$ select state_code, city_code, custom_state, custom_city from pg_temp.saved('away@example.test') $$,
  $$ values ('OTHER', null::text, 'Québec', 'L''Île-Perrot') $$, 'keeps international names, trimmed');
select pg_temp.sign_up('long@example.test', 'OTHER', p_custom_state => repeat('é', 80), p_custom_city => repeat('é', 100));
select is((select char_length(custom_state) + char_length(custom_city) from pg_temp.saved('long@example.test')), 180,
  'counts letters, not bytes');
select pg_temp.sign_up('upstate@example.test', p_city => 'other', p_custom_city => '  ');
select results_eq($$ select city_code, custom_city from pg_temp.saved('upstate@example.test') $$,
  $$ values ('other', null::text) $$, 'Other city needs no name');

select pg_temp.sign_up(c || '@example.test', 'NJ', c, p_referral => 'founders')
from unnest(array['east_windsor', 'hightstown']) as c;
select results_eq(
  $$ select city_code, referral_source from private.waitlist_signups where referral_source = 'founders' order by city_code $$,
  $$ values ('east_windsor', 'founders'), ('hightstown', 'founders') $$,
  'saves the founders'' home towns, and hearing about us from them');
select throws_ok($$ select pg_temp.sign_up(p_state => 'NY', p_city => 'hightstown') $$, '22023', 'invalid city',
  'but not in another state');

select throws_ok($$ select pg_temp.sign_up(p_platform => 'windows') $$, '22023', 'invalid platform', 'refuses other phones');
select throws_ok($$ select pg_temp.sign_up(p_referral => 'TikTok') $$, '22023', 'invalid referral source',
  'refuses other sources');
select throws_ok(format('select pg_temp.sign_up(p_adult => %L, p_consent => %L)', a, c), '22023', 'consent is required',
  format('refuses age %L with consent %L', a, c))
from (values (false, true), (null, true), (true, false), (true, null)) as v (a, c);
select throws_ok(format('select pg_temp.sign_up(p_version => %L)', v), '22023', 'invalid consent version',
  format('refuses the notice %L', v))
from unnest(array[null, '1999-01-01', '2026-12-17']) as v;

-- The tables hold the same rules, in case a later function forgets one.
select throws_ok(format('update private.waitlist_signups set %s where email = ''friend@example.test''', c), s, null,
  'the table refuses: ' || c)
from (values
  ('city_code = ''hoboken''', '23503'), ('state_code = ''CA''', '23514'), ('state_code = ''OTHER''', '23514'),
  ('custom_state = ''Ohio''', '23514'), ('custom_city = ''Ithaca''', '23514'), ('platform = ''windows''', '23514'),
  ('referral_source = ''mail''', '23514'), ('email = null', '23514'), ('email = ''nope''', '23514'),
  ('state_code = null', '23514'), ('request_count = 6', '23514'), ('status = ''confirmed''', '23514'),
  ('confirmed_at = now()', '23514'), ('status = ''unsubscribed'', unsubscribed_at = now()', '23514'),
  ('status = ''suppressed'', suppressed_at = now(), email = null, state_code = null', '23514')
) as v (c, s);

-- ---------------------------------------------------------------------------
-- Signing up again
-- ---------------------------------------------------------------------------
select pg_temp.sign_up('FRIEND@example.test', 'NJ');
select results_eq($$ select state_code, answers_version, request_count from pg_temp.saved() $$, $$ values ('NY', 1, 1) $$,
  'within 10 minutes nothing changes');
update private.waitlist_signups set requested_at = now() - interval '9 minutes 59 seconds' where email = 'friend@example.test';
select pg_temp.sign_up(p_state => 'NJ');
select is((select state_code from pg_temp.saved()), 'NY', 'not even a second early');
update private.waitlist_signups set requested_at = now() - interval '10 minutes' where email = 'friend@example.test';
select pg_temp.sign_up('FRIEND@example.test', 'NJ', 'hoboken');
select results_eq($$ select state_code, city_code, answers_version, request_count, requested_at from pg_temp.saved() $$,
  $$ values ('NJ', 'hoboken', 2, 2, now()) $$, 'after 10 minutes the new answers replace the old ones');
select is((select count(*)::int from private.waitlist_consents as c join pg_temp.saved() as s on s.id = c.signup_id), 2,
  'and the consent is recorded again');
update private.waitlist_signups set requested_at = now() - interval '1 day', request_count = 5
where email_key = private.waitlist_email_key('friend@example.test');
select pg_temp.sign_up(p_state => 'PA');
select results_eq($$ select state_code, request_count from pg_temp.saved() $$, $$ values ('NJ', 5) $$,
  'an address nobody confirms is emailed 5 times at most');

update private.waitlist_signups set status = 'confirmed', confirmed_at = now()
where email_key = private.waitlist_email_key('friend@example.test');
select lives_ok($$ select pg_temp.sign_up(p_state => 'PA') $$, 'signing up a confirmed address looks like any other');
select results_eq($$ select status, state_code, answers_version from pg_temp.saved() $$, $$ values ('confirmed', 'NJ', 2) $$,
  'but nobody else can change their answers');

update private.waitlist_signups set status = 'unsubscribed', unsubscribed_at = now(), email = null, state_code = null,
  city_code = null where email_key = private.waitlist_email_key('friend@example.test');
select is_empty($$ select 1 from private.waitlist_signups as s where s::text ilike '%friend@example.test%' $$,
  'an unsubscribed row holds no address');
select pg_temp.sign_up(p_state => 'PA');
select results_eq(
  $$ select status, state_code, answers_version, request_count, confirmed_at, unsubscribed_at from pg_temp.saved() $$,
  $$ values ('pending', 'PA', 3, 1, null::timestamptz, null::timestamptz) $$,
  'someone who left can ask again, and must confirm again');

update private.waitlist_signups set status = 'suppressed', suppressed_at = now(), suppression_reason = 'spam_complaint',
  email = null, state_code = null where email_key = private.waitlist_email_key('friend@example.test');
select lives_ok($$ select pg_temp.sign_up() $$, 'a suppressed address looks like any other');
select results_eq($$ select status, email from pg_temp.saved() $$, $$ values ('suppressed', null::text) $$,
  'but stays off the list');

-- ---------------------------------------------------------------------------
-- History
-- ---------------------------------------------------------------------------
select throws_ok($$ update private.waitlist_consents set event = 'confirmed' $$, '42501', null, 'consent history is never edited');
select throws_ok($$ update private.waitlist_notices set consent_text = 'Something else' $$, '42501', null,
  'nor is the wording people agreed to');
select lives_ok($$ update private.waitlist_notices set accepted = false where version = '2000-01-01' $$,
  'a notice can be retired');

-- ---------------------------------------------------------------------------
-- Retention, at a fixed time
-- ---------------------------------------------------------------------------
delete from private.waitlist_signups;
select is_empty('select 1 from private.waitlist_consents', 'deleting a signup deletes its consent history');

\set clock '''2027-06-15 12:00:00+00'''
create temporary table cases (name text, status text, requested_at timestamptz, ended_at timestamptz, launched_at timestamptz);
insert into cases values
  ('pending_kept', 'pending', :clock::timestamptz - interval '14 days' + interval '1 second', null, null),
  ('pending_gone', 'pending', :clock::timestamptz - interval '14 days', null, null),
  ('confirmed_kept', 'confirmed', :clock::timestamptz - interval '12 months' + interval '1 second', null, null),
  ('confirmed_gone', 'confirmed', :clock::timestamptz - interval '12 months', null, null),
  ('launched_kept', 'confirmed', :clock::timestamptz - interval '2 months', null, :clock::timestamptz - interval '30 days' + interval '1 second'),
  ('launched_gone', 'confirmed', :clock::timestamptz - interval '2 months', null, :clock::timestamptz - interval '30 days'),
  ('left_kept', 'unsubscribed', :clock::timestamptz - interval '20 months', :clock::timestamptz - interval '12 months' + interval '1 second', null),
  ('left_gone', 'unsubscribed', :clock::timestamptz - interval '20 months', :clock::timestamptz - interval '12 months', null),
  ('bounced_kept', 'suppressed', :clock::timestamptz - interval '20 months', :clock::timestamptz - interval '12 months' + interval '1 second', null),
  ('bounced_gone', 'suppressed', :clock::timestamptz - interval '20 months', :clock::timestamptz - interval '12 months', null);
insert into private.waitlist_signups (email_key, status, email, state_code, notice_version, requested_at, confirmed_at,
  unsubscribed_at, suppressed_at, suppression_reason, launch_emailed_at)
select private.waitlist_email_key(name || '@example.test'), status,
  case when status in ('pending', 'confirmed') then name || '@example.test' end,
  case when status in ('pending', 'confirmed') then 'NY' end,
  '2000-01-01', requested_at,
  case when status = 'confirmed' then requested_at end,
  case when status = 'unsubscribed' then ended_at end,
  case when status = 'suppressed' then ended_at end,
  case when status = 'suppressed' then 'hard_bounce' end,
  launched_at
from cases;
select is(private.purge_waitlist(:clock), 5, 'each deadline deletes one signup');
select results_eq(
  $$ select c.name from cases as c
    where exists (select 1 from private.waitlist_signups as s where s.email_key = private.waitlist_email_key(c.name || '@example.test'))
    order by c.name $$,
  $$ values ('bounced_kept'), ('confirmed_kept'), ('launched_kept'), ('left_kept'), ('pending_kept') $$,
  'and a second before it, keeps one');
select is((select schedule from cron.job where jobname = 'purge-waitlist'), '29 4 * * *', 'the purge runs every day');

select * from finish();
rollback;
