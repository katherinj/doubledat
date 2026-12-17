-- Moderation, part 3: a filter for slurs and explicit terms on text other people see (DD-TDD-001 section 9, T-13).
--
-- Names, bios, cities, custom labels and duo names are checked when they are saved. Triggers do it, so every way of
-- saving is covered, including ones added later. Chat has its own, softer check (a later slice).
--
-- CONTENT WARNING: this file lists slurs and explicit terms, because that is what it blocks.

-- ---------------------------------------------------------------------------
-- private.blocked_terms: the list. Staff can add or delete rows at any time; nothing else needs changing.
--   A term is one word or a phrase, in plain lower-case letters. It matches whole words, and their plural.
--   What isn't here is deliberate: words people use for themselves (queer, dyke, trans, butch, femme), everyday
--   swearing, and words with common innocent meanings. Reports cover those when they are used to hurt someone.
-- ---------------------------------------------------------------------------
create table private.blocked_terms (
  term text primary key check (term ~ '^[a-z]+( [a-z]+)*$'),
  -- Also match inside longer words. Only for terms no ordinary word contains.
  anywhere boolean not null default false,
  -- Real names (Kike is short for Enrique). Not checked in people's first names.
  allowed_in_names boolean not null default false,
  created_at timestamptz not null default now()
);

comment on table private.blocked_terms is
'Words and phrases refused in names, bios, cities, labels and duo names. Edited by staff; never shown to anyone.';

alter table private.blocked_terms enable row level security;
alter table private.blocked_terms force row level security;
revoke all on private.blocked_terms from public, anon, authenticated;

insert into private.blocked_terms (term, anywhere, allowed_in_names) values
  -- Slurs
  ('nigger', false, false), ('nigga', false, false), ('faggot', true, false), ('fag', false, false),
  ('tranny', false, false), ('trannies', false, false), ('shemale', true, false), ('kike', false, true),
  ('chink', false, false), ('gook', false, false), ('wetback', true, false), ('beaner', false, false),
  ('spic', false, false), ('paki', false, false), ('raghead', true, false), ('towelhead', true, false),
  ('retard', false, false), ('retarded', false, false),
  -- Hate and threats
  ('heil hitler', false, false), ('sieg heil', false, false), ('white power', false, false),
  ('kill yourself', false, false), ('kys', false, false),
  -- Explicit
  ('fuck', true, false), ('cunt', false, false), ('blowjob', true, false), ('handjob', true, false),
  ('cumshot', true, false), ('cumslut', true, false), ('gangbang', true, false), ('deepthroat', true, false),
  ('dick pic', false, false), ('big dick', false, false), ('suck dick', false, false), ('suck my dick', false, false),
  ('big cock', false, false), ('suck cock', false, false), ('suck my cock', false, false),
  -- Sexualizing minors
  ('jailbait', true, false), ('child porn', false, false), ('underage sex', false, false);

-- ---------------------------------------------------------------------------
-- private.text_variants(text): the ways a text might be read, each as lower-case words with single spaces and a
-- space at both ends. Undoes the usual disguises: accents, look-alike letters, digits and symbols for letters,
-- stretched letters, and letters spaced apart.
-- ---------------------------------------------------------------------------
create function private.text_variants(p_text text) returns setof text
language sql
immutable
set search_path = ''
as $$
  with plain as (
    select translate(
      -- Compatibility forms (fullwidth, styled letters) to plain ones, then drop accents and invisible characters.
      regexp_replace(
        lower(normalize(coalesce(p_text, ''), nfkd)), '[̀-ͯ­​-‏⁠﻿]', '', 'g'
      ),
      -- Cyrillic letters that look Latin. Postgres counts "_" as part of a word, so it becomes a space.
      'аеіорсухкѕ_', 'aeiopcyxks '
    ) as t
  ),
  spelled as (
    select t from plain
    union
    -- Digits and symbols as letters, leaving real numbers alone. "!" counts only inside a word.
    select translate(
      regexp_replace(regexp_replace(t, '\m[0-9]+\M', ' ', 'g'), '!(?=[a-z])', 'i', 'g'), '013457@$', 'oieastas'
    ) from plain
  ),
  unstretched as (
    -- "fuuuck" is "fuck", but a stretched double letter should stay double. Ordinary doubles are never touched, so
    -- no word turns into a different one (Niger stays Niger).
    select regexp_replace(t, '([a-z])\1{2,}', '\1', 'g') as t from spelled
    union
    select regexp_replace(t, '([a-z])\1{2,}', '\1\1', 'g') from spelled
  ),
  joined as (
    select t from unstretched
    union
    -- "f.u c-k": single letters with anything between them.
    select regexp_replace(t, '(?<=\m[a-z])[^a-z0-9]+(?=[a-z]\M)', '', 'g') from unstretched
  )
  select distinct ' ' || btrim(regexp_replace(t, '[^a-z0-9]+', ' ', 'g')) || ' ' from joined
$$;

-- private.text_allowed(text, is_name): false when the text has a blocked term in any reading.
create function private.text_allowed(p_text text, p_is_name boolean default false) returns boolean
language sql
stable
set search_path = ''
as $$
  select p_text is null or not exists (
    select 1
    from private.text_variants(p_text) as v, private.blocked_terms as b
    where not (p_is_name and b.allowed_in_names)
      and (
        position(' ' || b.term || ' ' in v) > 0
        or position(' ' || b.term || 's ' in v) > 0
        or (b.anywhere and position(b.term in v) > 0)
      )
  )
$$;

-- ---------------------------------------------------------------------------
-- Checks on save. Only text that changes is checked, so adding a term never stops someone editing the rest of
-- their profile. The app turns these messages into friendly ones; none of them repeats the text.
-- ---------------------------------------------------------------------------
create function private.check_profile_text() returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_new boolean := tg_op = 'INSERT';
begin
  if (v_new or new.first_name is distinct from old.first_name) and not private.text_allowed(new.first_name, true) then
    raise exception 'first name has a word that isn''t allowed' using errcode = '22023';
  end if;
  if (v_new or new.bio is distinct from old.bio) and not private.text_allowed(new.bio) then
    raise exception 'bio has a word that isn''t allowed' using errcode = '22023';
  end if;
  if (v_new or new.city is distinct from old.city) and not private.text_allowed(new.city) then
    raise exception 'city has a word that isn''t allowed' using errcode = '22023';
  end if;
  if (v_new or (new.pronouns, new.gender_identity, new.interested_in)
      is distinct from (old.pronouns, old.gender_identity, old.interested_in))
    and exists (
      select 1 from unnest(new.pronouns || new.gender_identity || new.interested_in) as label
      where not private.text_allowed(label)
    ) then
    raise exception 'a label has a word that isn''t allowed' using errcode = '22023';
  end if;
  return new;
end;
$$;

create function private.check_duo_text() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if (tg_op = 'INSERT' or new.name is distinct from old.name) and not private.text_allowed(new.name) then
    raise exception 'duo name has a word that isn''t allowed' using errcode = '22023';
  end if;
  return new;
end;
$$;

revoke all on function private.text_variants(text) from public, anon, authenticated;
revoke all on function private.text_allowed(text, boolean) from public, anon, authenticated;
revoke all on function private.check_profile_text() from public, anon, authenticated;
revoke all on function private.check_duo_text() from public, anon, authenticated;

create trigger profiles_check_text
before insert or update of first_name, bio, city, pronouns, gender_identity, interested_in on public.profiles
for each row execute function private.check_profile_text();

create trigger duos_check_text
before insert or update of name on public.duos
for each row execute function private.check_duo_text();
