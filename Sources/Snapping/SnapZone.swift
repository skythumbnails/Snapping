import AppKit

enum SnapZone: Equatable {
    case maximize
    case left, right, top, bottom
    case topLeft, topRight, bottomLeft, bottomRight

    /// How close (points) the cursor must be to a screen edge to trigger a zone.
    private static let edgeThreshold: CGFloat = 12
    /// Length of the corner regions measured along each edge.
    private static let cornerLength: CGFloat = 160

    /// The zone under the cursor, if any, together with the frame the window
    /// would snap to (both in AppKit coordinates).
    static func target(at point: NSPoint) -> (zone: SnapZone, frame: NSRect)? {
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(point, $0.frame, false) })
            ?? NSScreen.screens.first(where: { NSPointInRect(point, NSInsetRect($0.frame, -1, -1)) })
        else { return nil }

        let f = screen.frame
        let corner = min(cornerLength, f.width / 4, f.height / 4)
        let nearLeft = point.x - f.minX < edgeThreshold
        let nearRight = f.maxX - point.x < edgeThreshold
        let nearTop = f.maxY - point.y < edgeThreshold
        let nearBottom = point.y - f.minY < edgeThreshold

        // Top edge is split five ways: corners give quarters, the center band
        // maximizes, and the stretches in between give the top half.
        let maximizeBand = max(f.width * 0.15, corner)

        var zone: SnapZone?
        if nearTop {
            if point.x - f.minX < corner { zone = .topLeft }
            else if f.maxX - point.x < corner { zone = .topRight }
            else if abs(point.x - f.midX) < maximizeBand { zone = .maximize }
            else { zone = .top }
        } else if nearBottom {
            if point.x - f.minX < corner { zone = .bottomLeft }
            else if f.maxX - point.x < corner { zone = .bottomRight }
            else { zone = .bottom }
        } else if nearLeft {
            if f.maxY - point.y < corner { zone = .topLeft }
            else if point.y - f.minY < corner { zone = .bottomLeft }
            else { zone = .left }
        } else if nearRight {
            if f.maxY - point.y < corner { zone = .topRight }
            else if point.y - f.minY < corner { zone = .bottomRight }
            else { zone = .right }
        }

        guard let zone else { return nil }
        return (zone, zone.frame(in: screen.visibleFrame))
    }

    func frame(in vf: NSRect) -> NSRect {
        let halfW = (vf.width / 2).rounded()
        let halfH = (vf.height / 2).rounded()
        switch self {
        case .maximize:
            return vf
        case .left:
            return NSRect(x: vf.minX, y: vf.minY, width: halfW, height: vf.height)
        case .right:
            return NSRect(x: vf.minX + halfW, y: vf.minY, width: vf.width - halfW, height: vf.height)
        case .top:
            return NSRect(x: vf.minX, y: vf.minY + halfH, width: vf.width, height: vf.height - halfH)
        case .bottom:
            return NSRect(x: vf.minX, y: vf.minY, width: vf.width, height: halfH)
        case .topLeft:
            return NSRect(x: vf.minX, y: vf.minY + halfH, width: halfW, height: vf.height - halfH)
        case .topRight:
            return NSRect(x: vf.minX + halfW, y: vf.minY + halfH, width: vf.width - halfW, height: vf.height - halfH)
        case .bottomLeft:
            return NSRect(x: vf.minX, y: vf.minY, width: halfW, height: halfH)
        case .bottomRight:
            return NSRect(x: vf.minX + halfW, y: vf.minY, width: vf.width - halfW, height: halfH)
        }
    }
}
