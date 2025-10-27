# Raspberry Pi Grafana Kiosk

Boots a Raspberry Pi straight into a full-screen Grafana dashboard with:
- Auto-login to desktop
- Kiosk Chromium (no chrome, no dialogs)
- Auto-refresh, top nav hidden
- API key auth via systemd EnvironmentFile
- Cursor auto-hide
- Auto-retry until dashboard is reachable
- Auto-restart if Chromium crashes
- Optional watchdog reboot for network failures

## Quick start (on the Pi)

1) Enable autologin to desktop:
```bash
sudo raspi-config
# System Options → Boot / Auto Login → Desktop Autologin
```

2) Install and set up:
```bash
sudo apt-get update
sudo apt-get install -y chromium-browser x11-xserver-utils unclutter curl || true
# Some images use 'chromium' instead of 'chromium-browser'

git clone <your repo url>
cd raspi-grafana-kiosk
bash scripts/install.sh
```

3) The install script now prompts for your Grafana dashboard URL + API key and writes `/home/pi/.grafana-kiosk.env` (mode 600). Re-run it or edit the file manually later if you need to change values.

4) Enable and start the service:
```bash
sudo systemctl daemon-reload
sudo systemctl enable dashboard.service
sudo systemctl start dashboard.service
```

5) Reboot and enjoy:
```bash
sudo reboot
```

### Optional: watchdog for network failover
```bash
sudo apt-get install -y watchdog
sudo systemctl enable watchdog
sudo systemctl start watchdog
# or let the helper script handle everything (prompts for router ping target):
#   bash scripts/install-watchdog.sh
```

## SSH
This setup doesn’t affect SSH. Enable if needed:
```bash
sudo raspi-config
# Interface Options → SSH → Enable
```

## Logs
```bash
journalctl -u dashboard.service -f
```

## Security notes
- API key lives in `/home/pi/.grafana-kiosk.env` (not in repo, mode 600).
- Systemd reads it via `EnvironmentFile=`.
- Don’t commit your key. `.env.example` is a template only.

## License
MIT
