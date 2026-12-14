-- Slice 7: the four-person group chat of a match (DD-TDD-001 sections 5, 8 and 10; DD-UXD-001 D09).
--
-- Only the four people in an active match can read its messages, and only through RLS; nobody writes the
-- table directly. send_message() is the only way in. Realtime delivers new rows to subscribers under the same
-- RLS, so a client subscribed to someone else's match receives nothing. Read markers drive the Inbox's unread
-- dot. After an unmatch the chat is hidden from all four at once, and a daily job hard-deletes it 30 days later.

-- ===========================================================================
-- public.messages
-- ===========================================================================
create table public.messages (
  id bigint generated always as identity primary key,
  match_id uuid not null references public.matches (id) on delete cascade,
  sender_id uuid not null references public.profiles (id),
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);

comment on table public.messages is
'Group chat messages of a match. Readable by its four members while the match is active; written only by send_message().';

-- Ids only grow, so id order is send order: pages ("older than id X"), the newest message and unread counts
-- ("ids after my read marker") all use this one index.
create index messages_match_id_idx on public.messages (match_id, id desc);
create index messages_sender_idx on public.messages (sender_id);

alter table public.messages enable row level security;
alter table public.messages force row level security;

create policy messages_read_match_members on public.messages
for select to authenticated
using (
  deleted_at is null
  and exists (
    select 1 from public.matches as m
    where m.id = messages.match_id and m.status = 'active'
      and (m.duo_low in (select public.my_duo_ids()) or m.duo_high in (select public.my_duo_ids()))
  )
);

revoke all on public.messages from anon, authenticated;
grant select on public.messages to authenticated;

-- New messages reach the other three members over Realtime; RLS above decides who receives each row.
alter publication supabase_realtime add table public.messages;

-- ===========================================================================
-- public.chat_reads: how far each person has read in each chat (the unread dot).
-- ===========================================================================
create table public.chat_reads (
  match_id uuid not null references public.matches (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  last_read_message_id bigint not null default 0 check (last_read_message_id >= 0),
  updated_at timestamptz not null default now(),
  primary key (match_id, user_id)
);

comment on table public.chat_reads is
'The last message each person has seen in a chat. Readable only by that person; written only by RPCs.';

create index chat_reads_user_idx on public.chat_reads (user_id);

alter table public.chat_reads enable row level security;
alter table public.chat_reads force row level security;

create policy chat_reads_read_own on public.chat_reads
for select to authenticated
using (user_id = (select auth.uid()));

revoke all on public.chat_reads from anon, authenticated;
grant select on public.chat_reads to authenticated;

-- ===========================================================================
-- Helpers
-- ===========================================================================
-- The caller's active match, or 42501 "match not found" if it doesn't exist, has ended, or the caller isn't
-- in one of its duos. One error for all three so a guessed id reveals nothing.
create function private.require_my_match(p_uid uuid, p_match_id uuid) returns public.matches
language plpgsql
stable
set search_path = ''
as $$
declare
  v_match public.matches;
begin
  select m.* into v_match
  from public.matches as m
  where m.id = p_match_id
    and m.status = 'active'
    and exists (
      select 1 from public.duos as d
      where d.id in (m.duo_low, m.duo_high) and p_uid in (d.member_a, d.member_b) and d.status <> 'dissolved'
    );
  if not found or private.duos_blocked(v_match.duo_low, v_match.duo_high) then
    raise exception 'match not found' using errcode = '42501';
  end if;
  return v_match;
end;
$$;

revoke all on function private.require_my_match(uuid, uuid) from public, anon, authenticated;

-- ===========================================================================
-- RPCs
-- ===========================================================================
-- send_message(match_id, body): posts to the group chat. Trims the body; 1 to 2,000 characters;
-- 30 messages a minute per person. Marks the chat read up to the new message for the sender.
create function public.send_message(p_match_id uuid, p_body text) returns public.messages
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_match public.matches := private.require_my_match(v_uid, p_match_id);
  v_body text := btrim(coalesce(p_body, ''));
  v_message public.messages;
begin
  if char_length(v_body) not between 1 and 2000 then
    raise exception 'message must be 1 to 2000 characters' using errcode = '22023';
  end if;

  begin
    perform private.take_rate_limit(v_uid, 'chat_messages', interval '1 minute', 30);
  exception when sqlstate '54000' then
    raise exception 'too many messages, try again in a minute' using errcode = '54000';
  end;

  insert into public.messages (match_id, sender_id, body)
  values (v_match.id, v_uid, v_body)
  returning * into v_message;

  insert into public.chat_reads (match_id, user_id, last_read_message_id)
  values (v_match.id, v_uid, v_message.id)
  on conflict (match_id, user_id) do update
    set last_read_message_id = greatest(public.chat_reads.last_read_message_id, excluded.last_read_message_id),
      updated_at = now();

  return v_message;
end;
$$;

comment on function public.send_message is
'Posts a message to one of the caller''s active matches. 1 to 2,000 characters, 30 a minute.';

revoke all on function public.send_message(uuid, text) from public, anon;
grant execute on function public.send_message(uuid, text) to authenticated;

-- mark_chat_read(match_id, message_id): the caller has seen the chat up to message_id. Never moves backwards,
-- and never past the chat's newest message.
create function public.mark_chat_read(p_match_id uuid, p_message_id bigint) returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_profile();
  v_match public.matches := private.require_my_match(v_uid, p_match_id);
  v_upto bigint;
begin
  if p_message_id is null or p_message_id < 0 then
    raise exception 'message id must be zero or more' using errcode = '22023';
  end if;
  select least(p_message_id, coalesce(max(id), 0)) into v_upto
  from public.messages where match_id = v_match.id;

  insert into public.chat_reads (match_id, user_id, last_read_message_id)
  values (v_match.id, v_uid, v_upto)
  on conflict (match_id, user_id) do update
    set last_read_message_id = greatest(public.chat_reads.last_read_message_id, excluded.last_read_message_id),
      updated_at = now();
end;
$$;

comment on function public.mark_chat_read is 'Records how far the caller has read in one of their active chats.';

revoke all on function public.mark_chat_read(uuid, bigint) from public, anon;
grant execute on function public.mark_chat_read(uuid, bigint) to authenticated;

-- my_chats(): one row per active match of the caller's live duos, for the Inbox's chat rows:
-- the newest message (if any) and how many messages from the other three the caller hasn't read.
create function public.my_chats()
returns table (
  match_id uuid,
  last_message_id bigint,
  last_sender_id uuid,
  last_body text,
  last_at timestamptz,
  unread_count int
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    m.id,
    last.id,
    last.sender_id,
    last.body,
    last.created_at,
    (
      select count(*)::int from public.messages as u
      where u.match_id = m.id and u.deleted_at is null and u.sender_id <> (select auth.uid())
        and u.id > coalesce((
          select r.last_read_message_id from public.chat_reads as r
          where r.match_id = m.id and r.user_id = (select auth.uid())
        ), 0)
    )
  from public.matches as m
  left join lateral (
    select msg.id, msg.sender_id, msg.body, msg.created_at
    from public.messages as msg
    where msg.match_id = m.id and msg.deleted_at is null
    order by msg.id desc
    limit 1
  ) as last on true
  where m.status = 'active'
    and (m.duo_low in (select public.my_duo_ids()) or m.duo_high in (select public.my_duo_ids()))
    and not private.duos_blocked(m.duo_low, m.duo_high)
  order by coalesce(last.created_at, m.created_at) desc, m.id
$$;

comment on function public.my_chats is
'The caller''s active chats with the newest message and their unread count. Newest activity first.';

revoke all on function public.my_chats() from public, anon;
grant execute on function public.my_chats() to authenticated;

-- ===========================================================================
-- Retention: an ended match's chat is hidden at once (RLS) and hard-deleted 30 days later.
-- ===========================================================================
create function private.purge_ended_chats(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_deleted int;
begin
  delete from public.messages as msg
  using public.matches as m
  where m.id = msg.match_id and m.status = 'ended' and m.ended_at <= p_now - interval '30 days';
  get diagnostics v_deleted = row_count;

  delete from public.chat_reads as r
  using public.matches as m
  where m.id = r.match_id and m.status = 'ended' and m.ended_at <= p_now - interval '30 days';

  return v_deleted;
end;
$$;

revoke all on function private.purge_ended_chats(timestamptz) from public, anon, authenticated;

select cron.schedule('purge-ended-chats', '17 4 * * *', 'select private.purge_ended_chats()');
