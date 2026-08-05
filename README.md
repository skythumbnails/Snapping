# Snapping

Windows-style drag snapping for macOS. Drag any window to a screen edge and a
translucent preview shows where it will land; release to snap. Lives in the
menu bar, stays out of your way.

## Snap zones

- **Top edge, center** — maximize (fills the screen, like Windows)
- **Top edge, between center and corners** — top half
- **Bottom edge, middle** — bottom half
- **Left / right edge** — left / right half
- **Corners** (or the ends of any edge) — quarter of the screen

Works per-monitor, including portrait/rotated displays; the window snaps on
whichever screen the cursor is on.

## Install

1. Download `Snapping.dmg` from the [latest release](../../releases/latest),
   open it, and drag **Snapping** to **Applications**.
2. **Right-click Snapping → Open** the first time. The app isn't notarized by
   Apple, so a plain double-click is blocked; if macOS still refuses, approve
   it under **System Settings → Privacy & Security → "Open Anyway"**.
3. Grant **Accessibility** access when prompted (System Settings → Privacy &
   Security → Accessibility). Required to move other apps' windows — snapping
   starts working the moment it's granted, no restart needed.

A small split-rectangle icon appears in the menu bar with toggles for
**Enable Snapping** and **Launch at Login**, plus Quit.

## Build from source

Requires Xcode (macOS 13+):

```bash
./build.sh          # builds build/Snapping.app
./make-dmg.sh       # builds the app and packages build/Snapping.dmg
```

Note: the build is ad-hoc signed, so macOS ties the Accessibility grant to the
exact binary — after rebuilding, remove and re-add Snapping in the
Accessibility list if snapping stops working.

## How it works

No private APIs — just the Accessibility API:

- [SnapManager](Sources/Snapping/SnapManager.swift) watches global mouse
  events and confirms a window is actually being dragged (not text selection)
  by checking that the window moves with the cursor.
- [SnapZone](Sources/Snapping/SnapZone.swift) maps cursor position to edge and
  corner zones, sized per screen.
- [AccessibilityWindow](Sources/Snapping/AccessibilityWindow.swift) moves and
  resizes windows via `AXUIElement`.
- [OverlayWindow](Sources/Snapping/OverlayWindow.swift) draws the animated
  preview, tinted with your system accent color.

On macOS 15+ the system's own drag-to-edge tiling may trigger alongside this
app. If you see double behavior, turn off System Settings → Desktop & Dock →
"Drag windows to screen edges to tile".

## License

[MIT](LICENSE)
