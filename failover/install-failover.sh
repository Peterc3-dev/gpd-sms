#!/usr/bin/env bash
# Install the cellular-failover NetworkManager dispatcher. Run with sudo.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Run with sudo: sudo ./install-failover.sh"; exit 1; }
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

install -o root -g root -m 0755 \
  "$SRC_DIR/50-cellular-failover" \
  /etc/NetworkManager/dispatcher.d/50-cellular-failover

if [ ! -f /etc/cellular-failover.conf ]; then
  install -o root -g root -m 0644 \
    "$SRC_DIR/cellular-failover.conf.example" \
    /etc/cellular-failover.conf
  echo "Created /etc/cellular-failover.conf (template — EDIT IT)."
fi

echo "✓ dispatcher installed."
echo
echo "Next:"
echo "  1. Edit /etc/cellular-failover.conf — set CELL_UUID and WIFI_DEV."
echo "       find UUID:  nmcli -f NAME,UUID,TYPE connection show | grep gsm"
echo "  2. Stop the cellular profile from auto-connecting so 'down' sticks:"
echo "       nmcli connection modify <CELL_UUID> connection.autoconnect no"
echo
echo "Watch it work:  journalctl -t cellular-failover -f"
echo "Test:           nmcli radio wifi off   …then…   nmcli radio wifi on"
echo "Disable:        sudo rm /etc/NetworkManager/dispatcher.d/50-cellular-failover"
