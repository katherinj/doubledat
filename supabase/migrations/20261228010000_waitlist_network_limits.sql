-- The doubledat.co waitlist, part 2: limits per network, for the public `waitlist` Edge Function (docs/waitlist.md;
-- DD-TDD-001 section 11: T-10 and T-16).
--
-- Network addresses are never stored. Each counter belongs to a keyed hash of the address and the day, so counters
-- can't be traced to an address or linked from one day to the next. They are deleted within about two hours.

-- take_waitlist_slot(address, step, max): counts one request from a network this hour. False when it is over the
-- limit. Steps: 'try' for every request, before the bot check; 'signup' for those that pass it.
-- Anything that isn't an address shares one counter, so a missing address is limited, not let through.
create function public.take_waitlist_slot(p_address text, p_step text, p_max int) returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_network text := 'unknown';
  v_address inet;
  v_subject uuid;
begin
  if p_step is null or p_step not in ('try', 'signup') then
    raise exception 'invalid step' using errcode = '22023';
  end if;
  if p_max is null or p_max not between 1 and 10000 then
    raise exception 'invalid limit' using errcode = '22023';
  end if;

  if pg_input_is_valid(p_address, 'inet') then
    v_address := p_address::inet;
    -- One home or phone has a whole /64 of IPv6 addresses, so those count as one.
    v_network := case family(v_address)
      when 6 then network(set_masklen(v_address, 64))::text
      else host(v_address)
    end;
  end if;

  -- The waitlist's keyed hash. The prefix keeps networks apart from email addresses.
  v_subject := encode(substring(
    private.waitlist_email_key(format('network:%s:%s', (now() at time zone 'utc')::date, v_network)) for 16
  ), 'hex')::uuid;
  begin
    perform private.take_rate_limit(v_subject, 'waitlist_' || p_step, interval '1 hour', p_max);
  exception when sqlstate '54000' then
    return false;
  end;
  return true;
end;
$$;

comment on function public.take_waitlist_slot is
'For the waitlist Edge Function (service role only): counts a request against its network''s hourly limit.';

revoke all on function public.take_waitlist_slot(text, text, int) from public, anon, authenticated;
grant execute on function public.take_waitlist_slot(text, text, int) to service_role;

create index rate_limits_waitlist_idx on private.rate_limits (window_start)
where bucket in ('waitlist_try', 'waitlist_signup');

create function private.purge_waitlist_networks(p_now timestamptz default now()) returns int
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_count int;
begin
  -- The window is an hour long, so it has been over for at least a minute.
  delete from private.rate_limits
  where bucket in ('waitlist_try', 'waitlist_signup') and window_start <= p_now - interval '61 minutes';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke all on function private.purge_waitlist_networks(timestamptz) from public, anon, authenticated;

select cron.schedule('purge-waitlist-networks', '7 * * * *', 'select private.purge_waitlist_networks()');
