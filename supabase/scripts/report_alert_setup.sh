#!/usr/bin/env bash
# Turns on report alert emails for a hosted project (DD-TDD-001 sections 8 and 9):
#   1. Edge Function secrets for report-alert: the Postmark server token, who alerts come from and go to, and a
#      new REPORT_ALERT_SECRET.
#   2. The same secret and the function's URL in Vault, so the database wakes report-alert for each new report.
# Safe to run again: it replaces both copies. Open reports nobody was emailed about go out within a minute.
#
# Needs: PROJECT_REF in your shell, `supabase login`, and report-alert already deployed (merge to main does that).
# Asks for the Postmark token without showing it, and never prints secret values.
set -euo pipefail

ref="${PROJECT_REF:-}"
if ! [[ "$ref" =~ ^[a-z]{20}$ ]]; then
  echo "Set PROJECT_REF to the project's ref (20 lowercase letters, from its dashboard URL)." >&2
  exit 1
fi

address='^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
read -r -p "Send alerts to (email address): " to
read -r -p "Send alerts from (an address Postmark has verified): " from
for value in "$to" "$from"; do
  if ! [[ "$value" =~ $address ]]; then
    echo "That isn't an email address. Nothing changed." >&2
    exit 1
  fi
done
read -r -s -p "Postmark server API token (hidden): " token
echo
if ! [[ "$token" =~ ^[A-Za-z0-9-]{20,}$ ]]; then
  echo "That doesn't look like a Postmark server token. Nothing changed." >&2
  exit 1
fi

secret=$(openssl rand -hex 32)
url="https://$ref.supabase.co/functions/v1/report-alert"

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
chmod 700 "$workdir"

cat > "$workdir/functions.env" <<ENV
POSTMARK_SERVER_TOKEN=$token
REPORT_ALERT_FROM=$from
REPORT_ALERT_TO=$to
REPORT_ALERT_SECRET=$secret
ENV

# Safe to inline: the ref is checked above (letters only) and the secret is hex, so neither can contain a quote.
cat > "$workdir/vault.sql" <<SQL
delete from vault.secrets where name in ('report_alert_url', 'report_alert_secret');
select vault.create_secret('$url', 'report_alert_url');
select vault.create_secret('$secret', 'report_alert_secret');
SQL

echo "Project: $ref"
echo "  Alerts go to $to, from $from"
echo "  Edge Function secrets to set: POSTMARK_SERVER_TOKEN, REPORT_ALERT_FROM, REPORT_ALERT_TO, REPORT_ALERT_SECRET"
echo "  Vault secrets to replace: report_alert_url, report_alert_secret"
read -r -p "Apply these? [y/N] " answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) echo "Nothing changed."; exit 0 ;;
esac

supabase secrets set --remote="$ref" --env-file "$workdir/functions.env" --yes --agent no
supabase db query --remote="$ref" --file "$workdir/vault.sql" --yes --agent no >/dev/null

echo "Report alerts are on. File a test report in the app and check that the email arrives."
