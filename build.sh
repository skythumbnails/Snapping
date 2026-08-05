#!/bin/bash
# Builds Snapping.app into build/
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP="build/Snapping.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/Snapping "$APP/Contents/MacOS/Snapping"
cp Info.plist "$APP/Contents/Info.plist"

# The exFAT volume sprinkles AppleDouble ._ files into the bundle, which
# codesign rejects — strip them (and extended attributes) before signing.
find "$APP" -name '._*' -delete
xattr -cr "$APP" 2>/dev/null || true
codesign --force --sign - "$APP"

echo "Built $APP"
echo "Run with: open \"$APP\""
