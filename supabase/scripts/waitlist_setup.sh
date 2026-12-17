#!/usr/bin/env bash
# Sets up the website waitlist for a hosted project (docs/waitlist.md):
#   1. Edge Function secrets for waitlist, waitlist-dispatch and waitlist-postmark.
#   2. In Vault, how the database reaches waitlist-dispatch, and the key for hashing addresses if there is none yet.
#      An existing key is never replaced: every address would look new, including people who left.
# Safe to run again. It makes a new webhook password each time, so paste the new address into Postmark afterwards.
#
# Needs: PROJECT_REF in your shell, `supabase login`, the three functions deployed, and a Mac (it uses the clipboard).
# Asks for the keys without showing them, and never prints secret values.
set -euo pipefail

ref="${PROJECT_REF:-}"
if ! [[ "$ref" =~ ^[a-z]{20}$ ]]; then
  echo "Set PROJECT_REF to the project's ref (20 lowercase letters, from its dashboard URL)." >&2
  exit 1
fi
if ! command -v pbcopy >/dev/null; then
  echo "This script hands you Postmark's webhook address on the clipboard, which needs a Mac. Nothing changed." >&2
  exit 1
fi

read -r -p "Website address [https://doubledat.co]: " site
site="${site:-https://doubledat.co}"
if ! [[ "$site" =~ ^https://[a-z0-9.-]+\.[a-z]{2,}$ ]]; then
  echo "That should look like https://doubledat.co, with nothing after it. Nothing changed." >&2
  exit 1
fi
read -r -p "Send waitlist emails from (an address Postmark has verified): " from
if ! [[ "$from" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]]; then
  echo "That isn't an email address. Nothing changed." >&2
  exit 1
fi
read -r -s -p "Postmark server API token (hidden): " token
echo
if ! [[ "$token" =~ ^[A-Za-z0-9-]{20,}$ ]]; then
  echo "That doesn't look like a Postmark server token. Nothing changed." >&2
  exit 1
fi
read -r -s -p "Turnstile secret key (hidden): " turnstile
echo
# Cloudflare's test keys start with 1x, 2x or 3x. They let every bot in.
if ! [[ "$turnstile" =~ ^0x[A-Za-z0-9_-]{20,}$ ]]; then
  echo "That doesn't look like a real Turnstile secret key. Nothing changed." >&2
  exit 1
fi

dispatch=$(openssl rand -hex 32)
password=$(openssl rand -hex 32)
functions="$ref.supabase.co/functions/v1"

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
chmod 700 "$workdir"

cat > "$workdir/functions.env" <<ENV
WAITLIST_ORIGINS=$site
WAITLIST_SITE_URL=$site
TURNSTILE_SECRET_KEY=$turnstile
WAITLIST_DISPATCH_SECRET=$dispatch
WAITLIST_FROM=$from
POSTMARK_SERVER_TOKEN=$token
WAITLIST_POSTMARK_USER=postmark
WAITLIST_POSTMARK_PASSWORD=$password
ENV

# Safe to inline: the ref is checked above (letters only) and the secret is hex, so neither can contain a quote.
cat > "$workdir/vault.sql" <<SQL
delete from vault.secrets where name in ('waitlist_dispatch_url', 'waitlist_dispatch_secret');
select vault.create_secret('https://$functions/waitlist-dispatch', 'waitlist_dispatch_url');
select vault.create_secret('$dispatch', 'waitlist_dispatch_secret');
select vault.create_secret(encode(extensions.gen_random_bytes(32), 'hex'), 'waitlist_email_key')
where not exists (select 1 from vault.secrets where name = 'waitlist_email_key');
SQL

echo "Project: $ref"
echo "  Website: $site"
echo "  Emails come from $from"
echo "  Edge Function secrets to set: $(cut -d= -f1 "$workdir/functions.env" | paste -sd, - | sed 's/,/, /g')"
echo "  Vault secrets to replace: waitlist_dispatch_url, waitlist_dispatch_secret"
echo "  Vault secret to create only if it is missing: waitlist_email_key"
read -r -p "Apply these? [y/N] " answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) echo "Nothing changed."; exit 0 ;;
esac

supabase secrets set --remote="$ref" --env-file "$workdir/functions.env" --yes --agent no
supabase db query --remote="$ref" --file "$workdir/vault.sql" --yes --agent no >/dev/null
printf 'https://postmark:%s@%s/waitlist-postmark' "$password" "$functions" | pbcopy

echo "The waitlist's server side is set up."
echo "Postmark's webhook address is on your clipboard. It holds a password: paste it into Postmark (Webhooks, with"
echo "Bounce, Spam Complaint and Subscription Change on), then copy something else."
