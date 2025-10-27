#!/usr/bin/env bash
set -euo pipefail

# Require Grafana dashboard URL from env (matching kiosk + refresh settings)
: "${GRAFANA_URL:?GRAFANA_URL missing}"
URL="$GRAFANA_URL"

# Require API key from environment (provided by systemd EnvironmentFile or your shell)
: "${GRAFANA_API_KEY:?GRAFANA_API_KEY missing}"

# Pick chromium binary
CHROME_BIN="chromium-browser"
command -v "$CHROME_BIN" >/dev/null 2>&1 || CHROME_BIN="chromium"

# Wait until dashboard is reachable with auth header
until curl -Is -H "Authorization: Bearer $GRAFANA_API_KEY" "$URL" >/dev/null 2>&1; do
  sleep 2
done

# Launch in kiosk
exec "$CHROME_BIN" \
  --noerrdialogs \
  --disable-infobars \
  --kiosk "$URL" \
  --header="Authorization: Bearer $GRAFANA_API_KEY"
