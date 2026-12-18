begin;
create extension if not exists pgtap with schema extensions;

select no_plan();

-- ---------------------------------------------------------------------------
-- Fixtures. Every duo is a woman who dates men + a man who dates women, so all three see each other in Discover.
--   Duo A: Ana + Ben      Duo B: Cal + Dee      Duo C: Eve + Fay
--   Duo B and duo C have a match with one message from Cal.
-- ---------------------------------------------------------------------------
\set ana '''90000000-0000-0000-0000-000000000001'''
\set ben '''90000000-0000-0000-0000-000000000002'''
\set cal '''90000000-0000-0000-0000-000000000003'''
\set dee '''90000000-0000-0000-0000-000000000004'''
\set eve '''90000000-0000-0000-0000-000000000005'''
\set fay '''90000000-0000-0000-0000-000000000006'''
\set duo_a '''d9000000-0000-0000-0000-00000000000a'''
\set duo_b '''d9000000-0000-0000-0000-00000000000b'''
\set duo_c '''d9000000-0000-0000-0000-00000000000c'''
\set match_bc '''e9000000-0000-0000-0000-0000000000bc'''
\set cal_photo '''90000000-0000-0000-0000-000000000003/00000000-0000-0000-0000-0000000000c1.jpg'''
\set as_ana 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000001"}'', true); set local role authenticated;'
\set as_ben 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000002"}'', true); set local role authenticated;'
\set as_cal 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000003"}'', true); set local role authenticated;'
\set as_dee 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000004"}'', true); set local role authenticated;'
\set as_eve 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000005"}'', true); set local role authenticated;'
\set as_fay 'reset role; select set_config(''request.jwt.claims'', ''{"sub":"90000000-0000-0000-0000-000000000006"}'', true); set local role authenticated;'
\set as_owner 'reset role;'

-- Keep the local seed's duos and reports out of these tests.
update public.duos set status = 'paused' where status = 'active';
update private.reports set status = 'closed', closed_at = now() where status <> 'closed';

insert into auth.users (id, email)
select id, 'moderation-' || n || '@example.test'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay]::uuid[]) with ordinality as t(id, n);

insert into public.profiles (id, first_name, gender_identity, interested_in) values
  (:ana, 'Ana', '{woman}', '{man}'), (:ben, 'Ben', '{man}', '{woman}'),
  (:cal, 'Cal', '{man}', '{woman}'), (:dee, 'Dee', '{woman}', '{man}'),
  (:eve, 'Eve', '{woman}', '{man}'), (:fay, 'Fay', '{man}', '{woman}');

-- Everyone is in the same place, since Discover needs a location.
insert into private.profile_sensitive (user_id, birthdate, location)
select id, (current_date - interval '25 years')::date, 'SRID=4326;POINT(-97.743 30.267)'
from unnest(array[:ana, :ben, :cal, :dee, :eve, :fay]::uuid[]) as id;

insert into public.duos (id, member_a, member_b, invited_by, name, color, status, activated_at) values
  (:duo_a, :ana, :ben, :ana, 'Duo A', 'pink', 'active', now()),
  (:duo_b, :cal, :dee, :cal, 'Duo B', 'blue', 'active', now()),
  (:duo_c, :eve, :fay, :eve, 'Duo C', 'mint', 'active', now());

insert into public.photos (user_id, path, position, status)
select id, id::text || '/' || gen_random_uuid()::text || '.jpg', 1, 'approved'
from unnest(array[:ana, :ben, :dee, :eve, :fay]::uuid[]) as id;

insert into public.matches (id, duo_low, duo_high, mix_color) values (:match_bc, :duo_b, :duo_c, 'cotton_candy');
insert into public.messages (match_id, sender_id, body) values (:match_bc, :cal, 'hello from Cal');

-- ---------------------------------------------------------------------------
-- Locks: nobody but staff
-- ---------------------------------------------------------------------------
select ok(bool_and(relrowsecurity and relforcerowsecurity), 'holds and evidence have row level security enabled and forced')
from pg_class where oid in ('private.account_holds'::regclass, 'private.evidence'::regclass);
select ok(
  not has_table_privilege(r, t, 'select,insert,update,delete'),
  format('%s has no access to %s', r, t)
) from unnest(array['anon', 'authenticated']) as r,
  unnest(array['private.account_holds', 'private.evidence', 'private.report_queue']) as t;
select ok(
  not has_function_privilege(r, f, 'execute'),
  format('%s cannot run %s', r, f)
) from unnest(array['anon', 'authenticated']) as r,
  unnest(array[
    'private.hide_person(uuid, text)', 'private.suspend_person(uuid, text)', 'private.restore_person(uuid, text)',
    'private.close_report(uuid, text, text)', 'private.review_photo(uuid, boolean)',
    'private.keep_evidence(uuid, text)', 'private.lift_hold(uuid, jsonb)', 'private.reports_about(uuid)'
  ]) as f;
select ok(not has_function_privilege('anon', 'public.can_delete_my_files()', 'execute'),
  'signed-out callers cannot ask about files');

-- ---------------------------------------------------------------------------
-- A photo's file cannot be swapped
-- ---------------------------------------------------------------------------
:as_cal
select lives_ok(format($$insert into storage.objects (bucket_id, name) values ('photos', %L)$$, :cal_photo), 'Cal uploads a file');
select lives_ok(format('select public.add_photo(%L)', :cal_photo), 'and adds it as a photo');
:as_owner
select lives_ok(format('select private.review_photo(id, true) from public.photos where path = %L', :cal_photo), 'staff approve it');
-- What the Storage API does once its own delete policy allows it.
select set_config('storage.allow_delete_query', 'true', true);
:as_cal
delete from storage.objects where name = :cal_photo;
select is((select count(*)::int from storage.objects where name = :cal_photo), 0, 'Cal can delete their own file');
select throws_ok(format($$insert into storage.objects (bucket_id, name) values ('photos', %L)$$, :cal_photo), '42501', null,
  'but cannot upload a different file behind an approved photo');
:as_owner
insert into storage.objects (bucket_id, name) values ('photos', :cal_photo);

-- ---------------------------------------------------------------------------
-- Three different reporters hide someone; fewer don't
-- ---------------------------------------------------------------------------
:as_ana
select is((select count(*)::int from public.discover_duos(:duo_a) where duo_id = :duo_b), 1, 'Ana sees duo B');
select lives_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_b, 'harassment'), 'Ana reports duo B');
select lives_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_b, 'other'), 'and reports it again');
:as_ben
select lives_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_b, 'fake_profile'), 'Ben reports duo B');
:as_owner
select is_empty('select 1 from private.account_holds', 'three reports from two people hide nobody');
:as_eve
select lives_ok(format('select public.report(%L, (select id::text from public.messages where match_id = %L), %L)',
  'message', :match_bc, 'harassment'), 'Eve reports a message from Cal');
:as_owner
select results_eq('select user_id, kind, automatic from private.account_holds',
  format('values (%L::uuid, ''hidden'', true)', :cal), 'the third person to report Cal hides Cal, and not Dee');
:as_ana
select is((select count(*)::int from public.discover_duos(:duo_a) where duo_id = :duo_b), 0, 'duo B leaves Discover');
select throws_ok(format('select public.like_duo(%L, %L)', :duo_a, :duo_b), '42501', null, 'and cannot be liked');
select is((select count(*)::int from public.photos where user_id = :cal), 0, 'strangers can no longer see Cal''s photos');
select lives_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_b, 'safety'), 'it can still be reported');
:as_dee
select is((select count(*)::int from public.discover_duos(:duo_b)), 0, 'and duo B sees nobody in Discover either');
:as_cal
select lives_ok(format('select public.send_message(%L, %L)', :match_bc, 'still here'), 'a hidden person can still use their chats');
select throws_ok('select * from private.account_holds', '42501', null, 'and cannot look up why they see no one');

-- ---------------------------------------------------------------------------
-- The queue
-- ---------------------------------------------------------------------------
:as_owner
select is((select reason from private.report_queue limit 1), 'safety', 'the queue puts urgent reports first');
select is((select count(*)::int from private.report_queue), 5, 'and lists every open report');
select results_eq(
  $$select p ->> 'first_name', p ->> 'hold', (p ->> 'open_reporters')::int
    from private.report_queue, jsonb_array_elements(people) as p where target_type = 'message'$$,
  $$values ('Cal', 'hidden', 3)$$, 'each with who it is about, their hold and how many people reported them');

-- ---------------------------------------------------------------------------
-- Closing reports
-- ---------------------------------------------------------------------------
select throws_ok('select private.close_report(id, ''whatever'') from private.reports limit 1', '22023', null,
  'a report needs a real outcome to close');
select throws_ok('select private.close_report(gen_random_uuid(), ''dismissed'')', '22023', null, 'an unknown report cannot close');

-- Two active likes that could not match while Cal was hidden.
insert into public.duo_likes (from_duo, to_duo, liked_by, status) values
  (:duo_a, :duo_b, :ana, 'active'), (:duo_b, :duo_a, :dee, 'active');

select private.close_report(id, 'dismissed', 'no rule broken')
from (select id from private.reports where status <> 'closed' order by id limit 4) as r;
select is((select count(*)::int from private.account_holds), 1, 'Cal stays hidden while a report is open');
select private.close_report(id, 'dismissed') from private.reports where status <> 'closed';
select is_empty('select 1 from private.account_holds', 'dismissing the last one brings Cal back');
select is((select count(*)::int from public.matches where duo_low = :duo_a and duo_high = :duo_b), 1,
  'and duos that liked each other meanwhile match');
select throws_ok('select private.close_report(id, ''dismissed'') from private.reports limit 1', '22023', null,
  'a closed report cannot be closed again');
select is((select count(*)::int from private.audit_log where action = 'report_closed'), 5, 'every closed report is logged');

-- ---------------------------------------------------------------------------
-- Under 18: one report is enough, but a dismissed reporter can't do it again
-- ---------------------------------------------------------------------------
:as_ana
select lives_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_b, 'underage'), 'Ana, dismissed before, reports duo B as under 18');
:as_owner
select is_empty('select 1 from private.account_holds', 'which hides nobody by itself');
select is((select count(*)::int from private.report_queue where urgent), 1, 'but is in the queue as urgent');
:as_fay
select lives_ok(format('select public.report(%L, %L, %L)', 'duo', :duo_b, 'underage'), 'Fay reports duo B as under 18');
:as_owner
select results_eq('select user_id from private.account_holds order by user_id',
  format('values (%L::uuid), (%L::uuid)', :cal, :dee), 'one new under-18 report about a duo hides both people');
select private.close_report(id, 'action_taken') from private.reports where status <> 'closed';
select is((select count(*)::int from private.account_holds), 2, 'closing with action taken leaves holds alone');

-- A hide made by staff does not lift by itself.
select private.restore_person(:dee);
select private.hide_person(:cal, 'asked for ID');
:as_eve
select public.report('person', :cal::text, 'other');
:as_owner
select private.close_report(id, 'dismissed') from private.reports where status <> 'closed';
select is((select automatic from private.account_holds where user_id = :cal), false, 'a staff hide outlives dismissed reports');

-- ---------------------------------------------------------------------------
-- Evidence, then suspending
-- ---------------------------------------------------------------------------
insert into auth.sessions (id, user_id, created_at, updated_at) values (gen_random_uuid(), :cal, now(), now());
select lives_ok(format('select private.keep_evidence(%L, %L)', :cal, 'test'), 'staff can keep evidence');
select is((select snapshot #>> '{account,email}' from private.evidence), 'moderation-3@example.test', 'it keeps the account');
select is((select snapshot #>> '{messages,0,body}' from private.evidence), 'hello from Cal', 'the chats');
select is((select snapshot #>> '{photos,0,path}' from private.evidence), :cal_photo, 'the photo paths');
select is((select jsonb_array_length(snapshot -> 'sessions') from private.evidence), 1, 'and the sessions');
:as_cal
delete from storage.objects where name = :cal_photo;
:as_owner
select is((select count(*)::int from storage.objects where name = :cal_photo), 1, 'Cal can no longer delete the file');

insert into public.duo_invites (inviter, code_hash, expires_at) values (:cal, extensions.digest('XO999999', 'sha256'), now() + interval '7 days');
select lives_ok(format('select private.suspend_person(%L, %L)', :cal, 'confirmed'), 'staff can suspend someone');
select is((select kind from private.account_holds where user_id = :cal), 'suspended', 'a hide becomes a suspension');
select ok((select isfinite(banned_until) and banned_until > now() + interval '99 years' from auth.users where id = :cal), 'they cannot sign in');
select is((select count(*)::int from auth.sessions where user_id = :cal), 0, 'they are signed out');
select is((select count(*)::int from public.matches where status = 'active' and :duo_b in (duo_low, duo_high)), 0, 'their matches end');
select is((select count(*)::int from public.duo_invites where inviter = :cal), 0, 'their open invites stop');
select throws_ok(format('select private.hide_person(%L)', :cal), '22023', null, 'a suspension cannot be softened to a hide by accident');
:as_cal
select throws_ok('select * from public.create_invite()', '42501', 'account suspended', 'a token they still hold is refused');
select is((select count(*)::int from public.messages), 0, 'and reads no chats');
:as_eve
select is((select count(*)::int from public.profiles where id = :cal), 0, 'people they matched with no longer see them');
:as_owner
select lives_ok(format('select private.restore_person(%L, %L)', :cal, 'mistake'), 'staff can undo it');
select is((select banned_until from auth.users where id = :cal), null, 'they can sign in again');
select throws_ok(format('select private.restore_person(%L)', :cal), '22023', null, 'there is nothing left to restore');
select throws_ok('select private.suspend_person(gen_random_uuid())', '22023', null, 'an unknown person cannot be suspended');

-- Deleting the account erases everything except the evidence, which goes after a year.
select set_config('request.jwt.claims', json_build_object('sub', :cal, 'amr',
  json_build_array(json_build_object('method', 'otp', 'timestamp', extract(epoch from now())::bigint)))::text, true);
set local role authenticated;
select lives_ok('select public.request_account_deletion()', 'Cal deletes their account');
:as_owner
select private.erase_deleted_accounts();
select is((select first_name from public.profiles where id = :cal), 'Deleted user', 'the profile is erased');
select is((select snapshot #>> '{profile,first_name}' from private.evidence where user_id = :cal), 'Cal', 'the evidence is not');
select is(private.purge_evidence(now() + interval '364 days'), 0, 'evidence is kept for a year');
select is(private.purge_evidence(now() + interval '366 days'), 1, 'and then deleted');
select bag_eq($$select distinct action from private.audit_log where action not like 'account%'$$,
  $$values ('report_closed'), ('person_hidden'), ('person_restored'), ('person_suspended'), ('photo_approved'),
    ('evidence_kept'), ('evidence_purged')$$, 'every kind of staff action left a trace');

select * from finish();
rollback;
