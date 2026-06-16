#!/usr/bin/env bash
# Installer for gpd-sms: copies the script to ~/.local/bin and writes a desktop
# launcher pointing at it (auto-detecting an available terminal emulator).
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
mkdir -p "$BIN" "$APPS"

install -m 0755 "$SRC_DIR/gpd-sms" "$BIN/gpd-sms"
install -m 0755 "$SRC_DIR/siminfo" "$BIN/siminfo"

# pick the first available terminal emulator
TERM_EMU=""
for t in konsole alacritty kitty foot wezterm gnome-terminal xterm; do
  command -v "$t" >/dev/null 2>&1 && { TERM_EMU="$t"; break; }
done
[ -n "$TERM_EMU" ] || { echo "No terminal emulator found — install one (konsole/alacritty/kitty/…)"; exit 1; }

case "$TERM_EMU" in
  konsole)        EXEC="konsole --hide-menubar -e \"$BIN/gpd-sms\"" ;;
  gnome-terminal) EXEC="gnome-terminal -- \"$BIN/gpd-sms\"" ;;
  *)              EXEC="$TERM_EMU -e \"$BIN/gpd-sms\"" ;;
esac

cat > "$APPS/gpd-messages.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=GPD Messages
GenericName=SMS Terminal
Comment=Open your texts on demand — no notifications
Exec=$EXEC
Icon=mail-message-new
Terminal=false
Categories=Utility;
Keywords=sms;text;message;
StartupNotify=true
EOF
chmod +x "$APPS/gpd-messages.desktop"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPS" 2>/dev/null || true

echo "✓ installed  $BIN/gpd-sms"
echo "✓ installed  $BIN/siminfo"
echo "✓ launcher   $APPS/gpd-messages.desktop  (terminal: $TERM_EMU)"
case ":$PATH:" in *":$BIN:"*) ;; *) echo "! add $BIN to your PATH (e.g. in ~/.bashrc)";; esac
echo "Run 'gpd-sms' in a terminal, or launch 'GPD Messages' from your app menu."
echo "Run 'siminfo' for SIM/modem status. Failover dispatcher: see failover/README.md."
