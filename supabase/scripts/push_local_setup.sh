#!/usr/bin/env bash
# Wires push-dispatch up on the local stack, in dry-run mode (nothing is sent to Firebase): a shared secret goes
# to supabase/functions/.env (gitignored) for the function and to Vault for the database, which then wakes the
# function every minute and after each new notification. Run after `supabase start` or `supabase db reset`.
# Local only: refuses any API URL that isn't this machine.
#
# The edge runtime reads supabase/functions/.env only when the stack starts, so the secret it is already running
# with is reused. A new secret (first run) needs `supabase stop && supabase start` before the function accepts it.
set -euo pipefail
cd "$(dirname "$0")/../.."

status=$(supabase status --agent no -o env)
api_url=$(sed -n 's/^API_URL="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' <<<"$status")
case "$api_url" in
  http://127.0.0.1:*|http://localhost:*) ;;
  *) echo "Refusing to set up push for $api_url: local stack only." >&2; exit 1 ;;
esac

db=$(docker ps --format '{{.Names}}' | grep supabase_db | head -1 || true)
kong=$(docker ps --format '{{.Names}}' | grep supabase_kong | head -1 || true)
edge=$(docker ps --format '{{.Names}}' | grep supabase_edge_runtime | head -1 || true)
if [ -z "$db" ] || [ -z "$kong" ]; then
  echo "The local stack isn't fully running: run 'supabase start' first." >&2
  exit 1
fi

secret=""
if [ -n "$edge" ]; then
  secret=$(docker exec "$edge" printenv PUSH_DISPATCH_SECRET 2>/dev/null || true)
fi
restart_needed=false
if [ -z "$secret" ]; then
  secret=$(openssl rand -hex 32)
  restart_needed=true
fi
cat > supabase/functions/.env <<ENV
PUSH_DISPATCH_SECRET=$secret
PUSH_DRY_RUN=true
ENV

docker exec -i "$db" psql -U postgres -q -o /dev/null -v ON_ERROR_STOP=1 \
  -v url="http://$kong:8000/functions/v1/push-dispatch" -v secret="$secret" <<'SQL'
delete from vault.secrets where name in ('push_dispatch_url', 'push_dispatch_secret');
select vault.create_secret(:'url', 'push_dispatch_url');
select vault.create_secret(:'secret', 'push_dispatch_secret');
SQL

echo "push-dispatch is set up locally in dry-run mode."
if [ "$restart_needed" = true ]; then
  echo "The edge runtime isn't running or has no secret yet: run 'supabase stop && supabase start' (data is kept) so the function picks it up."
fi
