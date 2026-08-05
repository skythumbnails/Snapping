import AppKit

// The Accessibility API uses a top-left origin (y grows downward from the top
// of the primary display), while AppKit uses a bottom-left origin. All zone
// math happens in AppKit coordinates and is flipped only at the AX boundary.
enum Coordinates {
    private static var primaryScreenHeight: CGFloat {
        NSScreen.screens.first?.frame.maxY ?? 0
    }

    static func axPoint(fromCocoa point: NSPoint) -> CGPoint {
        CGPoint(x: point.x, y: primaryScreenHeight - point.y)
    }

    static func axRect(fromCocoa rect: NSRect) -> CGRect {
        CGRect(
            x: rect.minX,
            y: primaryScreenHeight - rect.maxY,
            width: rect.width,
            height: rect.height
        )
    }
}
