#!/usr/bin/env bash
# Installer for nbfc-xfce-tray (per-user; no root except the sudoers step).
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
BINDIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
APPDIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
BIN="$BINDIR/nbfc-fan"

echo "==> Installing nbfc-fan to $BIN"
install -Dm755 "$SRC/bin/nbfc-fan" "$BIN"

echo "==> Installing launcher (with right-click boost actions)"
mkdir -p "$APPDIR"
sed "s#@BIN@#$BIN#g" "$SRC/share/applications/nbfc-fan-control.desktop" \
    > "$APPDIR/nbfc-fan-control.desktop"
update-desktop-database "$APPDIR" 2>/dev/null || true

cat <<EOF

Done. Two manual steps remain:

1) Passwordless sudo (a panel click can't type a password). Run:
     sudo sed 's/YOURUSER/$USER/g' "$SRC/etc/sudoers.d/nbfc-fan" \\
       | sudo tee /etc/sudoers.d/nbfc-fan >/dev/null
     sudo chmod 0440 /etc/sudoers.d/nbfc-fan
     sudo visudo -c        # must say "parsed OK"

2) Add the panel widget (XFCE):
     Right-click panel -> Panel -> Add New Items -> "Generic Monitor"
     Right-click it -> Properties, set:
       Command: $BIN genmon
       Period : 5   (seconds)
     Left-click the widget to cycle modes; use the launcher's right-click
     menu (search "Fan Control") to jump to a specific level.

Try it now:  $BIN status
EOF
