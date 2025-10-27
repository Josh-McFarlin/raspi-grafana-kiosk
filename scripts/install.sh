#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

sudo apt-get update
sudo apt-get install -y chromium-browser x11-xserver-utils unclutter curl || true

# Some images ship 'chromium' instead of 'chromium-browser'
if ! command -v chromium-browser >/dev/null 2>&1 && ! command -v chromium >/dev/null 2>&1; then
  sudo apt-get install -y chromium || true
fi

# Install LXDE autostart
mkdir -p /home/pi/.config/lxsession/LXDE-pi
cp -f "$REPO_ROOT/lxde/autostart" /home/pi/.config/lxsession/LXDE-pi/autostart
chown -R pi:pi /home/pi/.config/lxsession

# Install kiosk script
cp -f "$REPO_ROOT/scripts/start-dashboard.sh" /home/pi/start-dashboard.sh
chmod 700 /home/pi/start-dashboard.sh
chown pi:pi /home/pi/start-dashboard.sh

# Install systemd service
sudo cp -f "$REPO_ROOT/systemd/dashboard.service" /etc/systemd/system/dashboard.service

ENV_PATH="/home/pi/.grafana-kiosk.env"
if [[ -f "$ENV_PATH" ]]; then
  read -r -p "Found existing $ENV_PATH. Overwrite? [y/N]: " overwrite_env
else
  overwrite_env="y"
fi

if [[ "$overwrite_env" =~ ^[Yy]$ ]]; then
  while :; do
    read -r -p "Grafana dashboard URL: " grafana_url
    [[ -n "$grafana_url" ]] && break
    echo "URL cannot be empty."
  done

  while :; do
    read -r -s -p "Grafana API key (input hidden): " grafana_api_key
    echo
    [[ -n "$grafana_api_key" ]] && break
    echo "API key cannot be empty."
  done

  cat > "$ENV_PATH" <<EOF
GRAFANA_URL=$grafana_url
GRAFANA_API_KEY=$grafana_api_key
EOF

  chmod 600 "$ENV_PATH"
  chown pi:pi "$ENV_PATH"
  echo "✅ Wrote secrets to $ENV_PATH"
else
  echo "ℹ️  Skipped overwriting $ENV_PATH"
fi

echo "✅ Install complete"
echo "Next:"
echo "  1) Run 'scripts/install-watchdog.sh' to set up watchdog to monitor connectivity."
echo "  2) sudo systemctl daemon-reload && sudo systemctl enable --now dashboard.service"
