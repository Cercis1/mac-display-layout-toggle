#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_BIN="$ROOT/Display Layout Toggle.app/Contents/MacOS/display-layout-toggle"
PLIST="$HOME/Library/LaunchAgents/com.kenny.display-layout-toggle.plist"

mkdir -p "$ROOT/bin" "$ROOT/logs" "$HOME/Library/LaunchAgents"

if [[ ! -x "$APP_BIN" || "${1:-}" == "--build" ]]; then
  "$ROOT/build.sh"
fi

cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.kenny.display-layout-toggle</string>
  <key>ProgramArguments</key>
  <array>
    <string>$APP_BIN</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>StandardOutPath</key>
  <string>$ROOT/logs/launchd.out.log</string>
  <key>StandardErrorPath</key>
  <string>$ROOT/logs/launchd.err.log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)" "$PLIST" >/dev/null 2>&1 || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
launchctl enable "gui/$(id -u)/com.kenny.display-layout-toggle"

echo "Installed and started."
echo "Hotkey: Ctrl+Option+Command+D"
echo "Log: $ROOT/logs/display-layout-toggle.log"
