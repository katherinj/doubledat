#!/usr/bin/env bash
# Checks the waitlist's hourly limit per network on a hosted project (docs/waitlist.md). The limit trusts the
# cf-connecting-ip header to be the visitor's real address, which only a hosted project can show:
#   1. Faking the header must not get around the limit.
#   2. Two networks must have separate limits. Otherwise a few visitors could lock everyone out.
# Saves nothing: it sends made-up confirm links, which don't work. Uses up this network's limit for an hour.
#
# Needs: PROJECT_REF in your shell, waitlist deployed and set up, and a phone that can share its connection.
set -euo pipefail

ref="${PROJECT_REF:-}"
if [[ "$ref" =~ ^[a-z]{20}$ ]]; then
  url="https://$ref.supabase.co/functions/v1/waitlist"
elif [[ "${WAITLIST_URL:-}" =~ ^http://127\.0\.0\.1:[0-9]+(/[a-z0-9/-]*)?$ ]]; then
  url="$WAITLIST_URL" # A local stand-in, to test this script.
else
  echo "Set PROJECT_REF to the project's ref (20 lowercase letters, from its dashboard URL)." >&2
  exit 1
fi
origin="${WAITLIST_ORIGIN:-https://doubledat.co}"
# WAITLIST_TRIES_PER_HOUR, if you changed it. A few more requests than this must be enough to hit the limit.
limit="${WAITLIST_TRIES_PER_HOUR:-100}"

# Prints the answer's status. Always IPv4, so one computer counts as one network.
send() {
  curl -4 -s -o /dev/null -w '%{http_code}' -m 20 "$url" -H "origin: $origin" -H 'content-type: application/json' "$@" \
    --data-raw "{\"action\":\"confirm\",\"token\":\"$(openssl rand -hex 32)\"}" || true
}

case "$(send)" in
  410) ;; # It ran, and the made-up link doesn't work.
  429) echo "This network is already over its limit. Try again in an hour." >&2; exit 1 ;;
  403) echo "The function refused $origin. Is it in WAITLIST_ORIGINS?" >&2; exit 1 ;;
  404) echo "The function isn't deployed." >&2; exit 1 ;;
  *) echo "The function isn't working. Run supabase/scripts/waitlist_setup.sh, then look at its logs." >&2; exit 1 ;;
esac

echo "1. Sending up to $((limit + 10)) requests, each claiming another address. This takes about a minute."
limited=0
refused=0
for n in $(seq $((limit + 10))); do
  status=$(send -H "cf-connecting-ip: 198.51.100.$((n % 250 + 1))" -H "x-forwarded-for: 198.51.100.$((n % 250 + 1))")
  case "$status" in
    429) limited=$n; break ;;
    403) refused=$((refused + 1)) ;;
    410) ;;
    *) echo "Stopped: unexpected answer $status." >&2; exit 1 ;;
  esac
done

if [ "$limited" -gt 0 ]; then
  echo "   ok: stopped after $limited requests, whatever address they claimed."
elif [ "$refused" -eq $((limit + 10)) ]; then
  echo "   ok: every request with a made-up address was refused."
  echo "   Using up the limit without one."
  for n in $(seq $((limit + 10))); do
    [ "$(send)" = 429 ] && limited=$n && break
  done
  if [ "$limited" -eq 0 ]; then
    echo "FAILED: there is no limit at all. Don't open the waitlist." >&2
    exit 1
  fi
else
  echo "FAILED: made-up addresses get around the limit. Don't open the waitlist." >&2
  exit 1
fi

echo "2. Connect this computer to your phone's hotspot, with any VPN off."
read -r -p "   Press Return when it's connected. "
case "$(send)" in
  410) echo "   ok: the other network has its own limit." ;;
  429)
    echo "FAILED: both networks share one limit, or this computer didn't switch. Check the connection and run this again" >&2
    echo "in an hour. If it fails again, don't open the waitlist." >&2
    exit 1
    ;;
  *) echo "Couldn't reach the function from the hotspot. Nothing was decided." >&2; exit 1 ;;
esac
echo "The limit works."
