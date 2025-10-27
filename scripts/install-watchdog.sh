#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

ENV_PATH="/home/pi/.grafana-kiosk.env"
WATCHDOG_CONF="/etc/watchdog.conf"

if [[ ! -f "$ENV_PATH" ]]; then
  echo "❌ Missing $ENV_PATH. Run scripts/install.sh first to create it."
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "$ENV_PATH"
set +a

: "${GRAFANA_URL:?GRAFANA_URL missing in $ENV_PATH}"

grafana_host="${GRAFANA_URL#*://}"
grafana_host="${grafana_host%%/*}"

read -r -p "Local network ping target (router) [192.168.1.1]: " router_target
router_target="${router_target:-192.168.1.1}"

echo "Installing watchdog..."
sudo apt-get install -y watchdog

sudo touch "$WATCHDOG_CONF"
sudo sed -i '/# --- grafana-kiosk start ---/,/# --- grafana-kiosk end ---/d' "$WATCHDOG_CONF"

sudo tee -a "$WATCHDOG_CONF" >/dev/null <<EOF
# --- grafana-kiosk start ---
# Added by scripts/install-watchdog.sh
ping = $router_target
ping = $grafana_host
# --- grafana-kiosk end ---
EOF

echo "Enabling watchdog service..."
sudo systemctl enable watchdog
sudo systemctl restart watchdog

echo "✅ Watchdog configured to ping:"
echo "   - $router_target"
echo "   - $grafana_host"
echo "Check /etc/watchdog.conf if you need to adjust targets."
