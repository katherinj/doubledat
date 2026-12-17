#!/usr/bin/env bash
# Checks that simultaneous waitlist signups for one address save one row, and simultaneous senders email it once
# (docs/waitlist.md). pgTAP can't: it runs in one session. Local databases only. Uses one made-up address and removes everything it added.
#
# Needs psql and a local stack with every migration applied. Pass its port: 54322 unless you changed it.
set -euo pipefail

port="${1:-}"
if ! [[ "$port" =~ ^[0-9]{4,5}$ ]]; then
  echo "Usage: bash supabase/scripts/waitlist_race_test.sh <local database port>" >&2
  exit 1
fi

# Always this machine, so it can't be pointed at a hosted project.
db() { PGPASSWORD=postgres psql -h 127.0.0.1 -p "$port" -U postgres -d postgres -XqAt -v ON_ERROR_STOP=1 "$@"; }

email="race-$$@example.test"
notice="1990-01-01"
row="from private.waitlist_signups where email_key = private.waitlist_email_key('$email')"
added_key=$(db -c "select count(*) = 0 from vault.secrets where name = 'waitlist_email_key'")
out=$(mktemp -d)

clean_up() {
  db -c "delete $row" -c "delete from private.waitlist_notices where version = '$notice'" || true
  if [ "$added_key" = t ]; then db -c "delete from vault.secrets where name = 'waitlist_email_key'" || true; fi
  rm -rf "$out"
}
trap clean_up EXIT

if [ "$(db -c "select exists (select 1 from private.waitlist_emails where sent_at is null and refused_at is null)")" = t ]; then
  echo "Other waitlist emails are waiting in this database, and this test would use them up. Nothing changed." >&2
  exit 1
fi

if [ "$added_key" = t ]; then
  db -c "select vault.create_secret(repeat('r', 64), 'waitlist_email_key')" >/dev/null
fi
db -c "insert into private.waitlist_notices (version, adult_text, consent_text, privacy_updated_on, accepted)
  values ('$notice', 'Test', 'Test', '$notice', true)"

# Twenty signups that all start at the same moment.
join_at_once() {
  local start pids=() failed=0
  start=$(db -c "select clock_timestamp() + interval '2 seconds'")
  for n in $(seq 20); do
    db -c "select pg_sleep_until('$start')" -c "select public.join_waitlist('$email', 'NY', null, null, null, null, null,
      true, true, '$notice')" >"$out/$n" 2>&1 &
    pids+=($!)
  done
  for pid in "${pids[@]}"; do wait "$pid" || failed=$((failed + 1)); done
  if [ "$failed" -gt 0 ]; then
    echo "FAILED: $failed of 20 signups raised an error" >&2
    cat "$out"/* >&2
    exit 1
  fi
}

# rows | answers_version | request_count | consents recorded
expect() {
  local got
  got=$(db -c "select count(*), max(answers_version), max(request_count),
    (select count(*) from private.waitlist_consents where signup_id in (select id $row)) $row")
  if [ "$got" != "$2" ]; then
    echo "FAILED: $1: expected $2, got $got" >&2
    exit 1
  fi
  echo "ok: $1"
}

join_at_once
expect "a new address is saved once" "1|1|1|1"

db -c "update private.waitlist_signups set requested_at = now() - interval '1 hour'
  where email_key = private.waitlist_email_key('$email')"
join_at_once
expect "a repeat after the wait counts once" "1|2|2|2"

db -c "update private.waitlist_signups set status = 'unsubscribed', unsubscribed_at = now(), email = null,
  state_code = null where email_key = private.waitlist_email_key('$email')"
join_at_once
expect "someone who left is added back once" "1|3|1|3"

# The earlier emails were replaced, so one is waiting. Twenty senders ask for it at the same moment.
start=$(db -c "select clock_timestamp() + interval '2 seconds'")
for n in $(seq 20); do
  db -c "select pg_sleep_until('$start')" -c "select count(*) from public.claim_waitlist_emails()" >"$out/$n" 2>&1 &
done
wait
claimed=$(cat "$out"/* | grep -c '^1$' || true)
none=$(cat "$out"/* | grep -c '^0$' || true)
if [ "$claimed|$none" != "1|19" ]; then
  echo "FAILED: one sender gets the email: $claimed did, $none did not" >&2
  exit 1
fi
echo "ok: one sender gets the email"
