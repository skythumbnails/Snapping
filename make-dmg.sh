#!/bin/bash
# Packages build/Snapping.app into build/Snapping.dmg
set -euo pipefail
cd "$(dirname "$0")"

./build.sh

# Stage on the local filesystem (not this exFAT volume) so AppleDouble ._
# files don't sneak into the image and break the app's signature.
STAGE="$(mktemp -d)/Snapping"
mkdir -p "$STAGE"
ditto --norsrc --noextattr --noacl "build/Snapping.app" "$STAGE/Snapping.app"
find "$STAGE" -name '._*' -delete
codesign --force --sign - "$STAGE/Snapping.app"
ln -s /Applications "$STAGE/Applications"

cat > "$STAGE/READ ME FIRST.txt" <<'EOF'
Snapping — Windows-style window snapping for macOS
==================================================

INSTALL
1. Drag Snapping.app onto the Applications folder shortcut.
2. Open Applications, then RIGHT-CLICK Snapping and choose "Open".
   (Plain double-click will be blocked the first time because the app
   isn't notarized by Apple. If macOS still refuses, go to
   System Settings > Privacy & Security and click "Open Anyway".)
3. When prompted, grant Accessibility access
   (System Settings > Privacy & Security > Accessibility > enable Snapping).
   This is required to move other apps' windows.

USE
- Drag a window to the top-center of the screen and release: maximize.
- Drag to the top edge between the center and a corner: top half.
- Drag to the middle of the bottom edge: bottom half.
- Drag to the left/right edge: snap to that half.
- Drag into a corner: snap to that quarter.
- Works on all monitors, including vertical/portrait displays.
- Menu bar icon (small split rectangle): enable/disable, launch at login, quit.
EOF

DMG="build/Snapping.dmg"
rm -f "$DMG"
hdiutil create -volname "Snapping" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
rm -rf "$(dirname "$STAGE")"

echo "Created $DMG"
