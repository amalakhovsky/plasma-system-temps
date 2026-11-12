#!/usr/bin/env bash
# Install or upgrade the CPU & GPU Temperature plasmoid for the current user.
set -euo pipefail
cd "$(dirname "$0")"
chmod +x package/contents/tools/temps.sh
ID=org.kde.plasma.systemtemps
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx "$ID"; then
    kpackagetool6 -t Plasma/Applet --upgrade package
else
    kpackagetool6 -t Plasma/Applet --install package
fi
echo "Installed $ID. Add it via right-click panel -> Add Widgets -> 'CPU & GPU Temperature'."
