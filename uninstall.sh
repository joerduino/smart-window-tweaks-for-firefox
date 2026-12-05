#!/bin/sh
# Removes Smart Window Tweaks from Firefox on macOS. Same argument as install.sh. Your prefs stay in about:config
# (search "smartwindow.tweaks"), where you can reset them; they do nothing without the script.
set -eu

APP=${1:-/Applications/Firefox.app}
RES="$APP/Contents/Resources"
PREF="$RES/defaults/pref/autoconfig.js"

if [ ! -d "$RES" ]; then
  echo "Firefox not found at $APP." >&2
  exit 1
fi
if [ ! -w "$RES" ]; then
  echo "No permission to write to $RES. Run it again with sudo: sudo sh uninstall.sh" >&2
  exit 1
fi
if [ -f "$PREF" ] && grep -q "smartwindow-tweaks.cfg" "$PREF"; then
  rm "$PREF"
fi
rm -f "$RES/smartwindow-tweaks.cfg"

echo "Removed from $APP."
if pgrep -x firefox >/dev/null 2>&1; then
  echo "Quit Firefox completely (Cmd+Q) and open it again."
fi
