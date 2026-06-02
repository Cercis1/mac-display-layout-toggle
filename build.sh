#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$ROOT/bin/display-layout-toggle"
APP="$ROOT/Display Layout Toggle.app"
APP_BIN="$APP/Contents/MacOS/display-layout-toggle"

mkdir -p "$ROOT/bin" "$ROOT/logs" "$APP/Contents/MacOS" "$APP/Contents/Resources"

clang "$ROOT/DisplayLayoutToggle.m" \
  -fobjc-arc \
  -framework Cocoa \
  -framework Carbon \
  -framework CoreGraphics \
  -framework ApplicationServices \
  -o "$BIN"

cp "$BIN" "$APP_BIN"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleExecutable</key>
  <string>display-layout-toggle</string>
  <key>CFBundleIdentifier</key>
  <string>com.kenny.display-layout-toggle</string>
  <key>CFBundleName</key>
  <string>Display Layout Toggle</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSUIElement</key>
  <true/>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

echo "Built: $BIN"
echo "Built app: $APP"
