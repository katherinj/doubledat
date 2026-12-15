#!/usr/bin/env bash
# One-time setup of the hosted staging project, for what migrations don't carry (DD-TDD-001 section 4):
#   1. Edge Function secrets for push-dispatch: APP_ENV=staging, PUSH_DRY_RUN=true (nothing goes to Firebase yet)
#      and a new PUSH_DISPATCH_SECRET. SENTRY_DSN too, if it is set in your shell.
#   2. The same secret and the function's URL in Vault, so the database wakes push-dispatch every minute.
# Safe to run again: it makes a new shared secret and replaces both copies.
#
# Needs: STAGING_PROJECT_REF in your shell, and `supabase login` (or SUPABASE_ACCESS_TOKEN).
# Run the first deploy (merge to main) before this, so the Vault schema and push-dispatch exist.
# Never prints secret values. Staging only: refuses to run without STAGING_PROJECT_REF.
set -euo pipefail
cd "$(dirname "$0")/../.."

ref="${STAGING_PROJECT_REF:-}"
if ! [[ "$ref" =~ ^[a-z]{20}$ ]]; then
  echo "Set STAGING_PROJECT_REF to the staging project's ref (20 lowercase letters, from its dashboard URL)." >&2
  exit 1
fi

secret=$(openssl rand -hex 32)
url="https://$ref.supabase.co/functions/v1/push-dispatch"

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
chmod 700 "$workdir"

{
  echo "APP_ENV=staging"
  echo "PUSH_DRY_RUN=true"
  echo "PUSH_DISPATCH_SECRET=$secret"
  if [ -n "${SENTRY_DSN:-}" ]; then echo "SENTRY_DSN=$SENTRY_DSN"; fi
} > "$workdir/functions.env"

# Safe to inline: the ref is checked above (letters only) and the secret is hex, so neither can contain a quote.
cat > "$workdir/vault.sql" <<SQL
delete from vault.secrets where name in ('push_dispatch_url', 'push_dispatch_secret');
select vault.create_secret('$url', 'push_dispatch_url');
select vault.create_secret('$secret', 'push_dispatch_secret');
SQL

names=$(cut -d= -f1 "$workdir/functions.env" | paste -sd, - | sed 's/,/, /g')
echo "Staging project: $ref"
echo "  Edge Function secrets to set: $names"
echo "  Vault secrets to replace: push_dispatch_url ($url), push_dispatch_secret"
read -r -p "Apply these to staging? [y/N] " answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) echo "Nothing changed."; exit 0 ;;
esac

supabase secrets set --remote="$ref" --env-file "$workdir/functions.env" --yes --agent no
supabase db query --remote="$ref" --file "$workdir/vault.sql" --yes --agent no >/dev/null

echo "Staging is set up: push-dispatch runs in dry-run mode and the database wakes it every minute."
