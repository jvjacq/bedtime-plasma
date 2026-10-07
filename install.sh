#!/usr/bin/env bash
# Install or update Bedtime: the script, its systemd user units and the panel widget.
set -euo pipefail
cd "$(dirname "$0")"

install -Dm755 bin/bedtime "$HOME/.local/bin/bedtime"

units="$HOME/.config/systemd/user"
install -Dm644 -t "$units" systemd/bedtime.service systemd/bedtime-tick.service systemd/bedtime.timer
systemctl --user daemon-reload
systemctl --user enable --now bedtime.timer
systemctl --user enable bedtime.service

if kpackagetool6 -t Plasma/Applet -l | grep -qx com.jvjacq.bedtime; then
    kpackagetool6 -t Plasma/Applet -u package
else
    kpackagetool6 -t Plasma/Applet -i package
fi

echo "Done. Add the Bedtime widget to a panel (Add Widgets → Bedtime)."
echo "If it was already on a panel, restart Plasma to load the new version:"
echo "  systemctl --user restart plasma-plasmashell"
