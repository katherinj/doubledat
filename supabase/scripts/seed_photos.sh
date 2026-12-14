#!/usr/bin/env bash
# Uploads the local seed's photo files after `supabase db reset`. seed.sql already created the photo rows;
# this draws a pastel tile with each person's initial (supabase/scripts/seed_photo_tiles.swift) and puts it in the
# private photos bucket at that row's path. Local only: it reads the local stack's keys from `supabase status`
# and refuses any other API URL. macOS only (the tiles are drawn with AppKit).
set -euo pipefail
cd "$(dirname "$0")/../.."

status=$(supabase status --agent no -o env)
api_url=$(sed -n 's/^API_URL="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' <<<"$status")
service_key=$(sed -n 's/^SERVICE_ROLE_KEY="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' <<<"$status")
case "$api_url" in
  http://127.0.0.1:*|http://localhost:*) ;;
  *) echo "Refusing to upload seed photos to $api_url: local stack only." >&2; exit 1 ;;
esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

db_container=$(docker ps --format '{{.Names}}' | grep supabase_db | head -1)
docker exec -i "$db_container" psql -U postgres -tA -F $'\t' \
  -c "select ph.path, p.first_name from public.photos as ph join public.profiles as p on p.id = ph.user_id order by ph.path" \
  > "$work/list.tsv"

swift supabase/scripts/seed_photo_tiles.swift "$work/tiles" < "$work/list.tsv"

# Eight uploads at a time.
export api_url service_key work
cut -f1 "$work/list.tsv" | xargs -P 8 -n 1 sh -c \
  'curl -sf -o /dev/null -X POST "$api_url/storage/v1/object/photos/$1" -H "Authorization: Bearer $service_key" \
    -H "Content-Type: image/jpeg" -H "x-upsert: true" --data-binary "@$work/tiles/$1"' _
count=$(wc -l < "$work/list.tsv" | tr -d ' ')
echo "Uploaded $count seed photos."
