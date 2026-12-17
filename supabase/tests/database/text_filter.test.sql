begin;
create extension if not exists pgtap with schema extensions;

select no_plan();

\set ana '''a1000000-0000-0000-0000-000000000001'''
\set ben '''a1000000-0000-0000-0000-000000000002'''
\set duo '''da000000-0000-0000-0000-000000000001'''
\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"a1000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_owner 'reset role;'

-- ---------------------------------------------------------------------------
-- Locks
-- ---------------------------------------------------------------------------
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'private.blocked_terms'::regclass),
  'the list has row level security enabled and forced');
select ok(not has_table_privilege(r, 'private.blocked_terms', 'select,insert,update,delete'), format('%s cannot read the list', r))
from unnest(array['anon', 'authenticated']) as r;
select ok(not has_function_privilege(r, 'private.text_allowed(text, boolean)', 'execute'), format('%s cannot probe the filter', r))
from unnest(array['anon', 'authenticated']) as r;

-- ---------------------------------------------------------------------------
-- The matcher. A mild stand-in term keeps the disguises readable.
-- ---------------------------------------------------------------------------
insert into private.blocked_terms (term, anywhere) values ('badword', false), ('two words', false), ('zzbad', true);

select ok(not private.text_allowed(t), format('refuses "%s"', t)) from unnest(array[
  'badword', 'BADWORD', 'such a badword!', 'badwords', 'bádwörd', 'b4dw0rd', 'b@dword', 'baaaaadword', 'b a d w o r d',
  'b.a.d-w_o*r d', 'bаdwоrd', 'bad' || chr(8203) || 'word', 'ｂａｄｗｏｒｄ', 'two words', 'two... WORDS', 'xxzzbadxx',
  'badword!', '(badword)', 'hi' || chr(10) || 'badword'
]) as t;

select ok(private.text_allowed(t), format('allows "%s"', t)) from unnest(array[
  '', 'badwordy', 'bad word', 'two nice words', 'I am 25', '4 0 4', 'J. R. R. Tolkien fan', '...'
]) as t;
select ok(private.text_allowed(null), 'allows no text at all');

-- ---------------------------------------------------------------------------
-- The list: who people are, and ordinary words, stay allowed
-- ---------------------------------------------------------------------------
select ok(private.text_allowed(t), format('"%s" is allowed', t)) from unnest(array[
  'queer', 'Queer and proud', 'dyke', 'gay', 'lesbian', 'trans woman', 'transgender', 'transsexual', 'bisexual',
  'butch', 'femme', 'two-spirit', 'intersex', 'asexual', 'pansexual', 'genderfluid', 'nonbinary', 'ze/zir', 'fae/faer',
  'Niger', 'Nigeria', 'Nigerian food', 'Río Negro', 'Montenegro', 'Scunthorpe', 'Pakistan', 'Pakistani', 'Spice market',
  'Maine Coon dad', 'cocktails', 'summa cum laude', 'snickers', 'sniggering', 'Moby Dick', 'assassin', 'class of 2019',
  'Van Dyke', 'flame retardant', 'Essex', 'grape soda', 'analyst', 'therapist', 'Cockburn', 'damn good tacos', 'fagioli'
]) as t;
select ok(not private.text_allowed(term), 'every listed term is refused') from private.blocked_terms;
select ok(private.text_allowed('Kike', true) and not private.text_allowed('Kike'), 'a real name is fine as a name only');

select is_empty(
  $$select id from public.profiles as p where not private.text_allowed(p.first_name, true) or not private.text_allowed(p.bio)
    or not private.text_allowed(p.city)
    union all select id from public.duos as d where not private.text_allowed(d.name)$$,
  'nothing in the seed is refused'
);

-- ---------------------------------------------------------------------------
-- Saving
-- ---------------------------------------------------------------------------
insert into auth.users (id, email) values (:ana, 'filter-1@example.test'), (:ben, 'filter-2@example.test');
insert into public.profiles (id, first_name, bio) values (:ana, 'Ana', 'Hello'), (:ben, 'Ben', null);
insert into public.duos (id, member_a, member_b, invited_by, status) values (:duo, :ana, :ben, :ana, 'pending');

:as_ana
select throws_ok('select public.update_profile(''Badword'')', '22023', 'first name has a word that isn''t allowed', 'a first name is checked');
select throws_ok('select public.update_profile(''Ana'', p_bio => ''I said b4dword'')', '22023', 'bio has a word that isn''t allowed',
  'a bio is checked');
select throws_ok('select public.update_profile(''Ana'', p_pronouns => ''{she/her,badword}'')', '22023',
  'a label has a word that isn''t allowed', 'custom pronouns are checked');
select throws_ok('select public.update_profile(''Ana'', p_gender_identity => ''{badword}'')', '22023', null, 'custom genders are checked');
select throws_ok('select public.update_profile(''Ana'', p_interested_in => ''{badword}'')', '22023', null, 'and who they date');
select throws_ok(
  'select public.complete_profile(''Ana'', (current_date - interval ''25 years'')::date, p_city => ''Badword City'')',
  '22023', 'city has a word that isn''t allowed', 'a city is checked');
select throws_ok(format('select public.create_duo(%L, ''The Badwords'', ''pink'')', :duo), '22023',
  'duo name has a word that isn''t allowed', 'a duo name is checked');
select lives_ok(format('select public.create_duo(%L, ''The Taco Twins'', ''pink'')', :duo), 'a fine duo name is saved');
select lives_ok('select public.update_profile(''Ana'', ''{she/her}'', ''{queer woman}'', ''{women}'', p_bio => ''Tacos'')',
  'a fine profile is saved');

-- A term added later doesn't lock anyone out of the rest of their profile.
:as_owner
insert into private.blocked_terms (term) values ('tacos');
:as_ana
select lives_ok('select public.update_profile(''Annie'', ''{she/her}'', ''{queer woman}'', ''{women}'', p_bio => ''Tacos'')',
  'an old bio with a newly blocked word doesn''t stop a new name');
select throws_ok('select public.update_profile(''Annie'', p_bio => ''More tacos'')', '22023', null, 'but a new bio with it is refused');

select * from finish();
rollback;
