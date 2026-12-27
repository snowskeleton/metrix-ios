#!/bin/bash
# install.sh: (re)install nugget's nightly launchd jobs:
#   net.snowskeleton.metrix-nightly    launch.sh at 4:00 (the nightly build)
#   net.snowskeleton.metrix-dashboard  dashboard.py every minute, which writes
#     ~/Library/Logs/metrix-nightly/index.html; "Metrix builds" on the
#     Desktop opens it in Safari
# Copies launch.sh and dashboard.py to ~/.metrix-nightly/. Needed only when
# one of those or a plist changes: nightly.sh and upload.sh run from the
# nightly clone, at origin/dev.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.metrix-nightly" "$HOME/Library/Logs/metrix-nightly"
cp "$here/launch.sh" "$here/dashboard.py" "$HOME/.metrix-nightly/"
chmod +x "$HOME/.metrix-nightly/launch.sh"
[[ -f "$HOME/.config/snowdoku/asc.env" ]] || echo "warning: no ~/.config/snowdoku/asc.env; uploads will fail"

for label in net.snowskeleton.metrix-nightly net.snowskeleton.metrix-dashboard; do
  plist="$HOME/Library/LaunchAgents/$label.plist"
  sed "s#__HOME__#$HOME#g" "$here/$label.plist" > "$plist"
  plutil -lint "$plist" > /dev/null
  launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$plist"
  echo "Loaded $label"
done

# Desktop shortcut to the page: a link to the file, which opens in Safari (a
# .webloc to a file:// URL won't open).
ln -sf "$HOME/Library/Logs/metrix-nightly/index.html" "$HOME/Desktop/Metrix builds.html"
echo "Desktop shortcut: ~/Desktop/Metrix builds.html"
