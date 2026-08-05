import AppKit
import ApplicationServices

/// Wraps the AXUIElement for a window so it can be moved and resized.
final class AccessibilityWindow {
    private let element: AXUIElement

    /// Finds the window under the given point (AX/top-left coordinates).
    init?(atAXPoint point: CGPoint) {
        let systemWide = AXUIElementCreateSystemWide()
        var hit: AXUIElement?
        guard AXUIElementCopyElementAtPosition(systemWide, Float(point.x), Float(point.y), &hit) == .success,
              let hitElement = hit else { return nil }

        if let window = Self.windowAncestor(of: hitElement) {
            element = window
        } else {
            return nil
        }
    }

    private static func windowAncestor(of element: AXUIElement) -> AXUIElement? {
        if role(of: element) == kAXWindowRole { return element }

        // Most elements expose their window directly.
        var value: CFTypeRef?
        if AXUIElementCopyAttributeValue(element, kAXWindowAttribute as CFString, &value) == .success,
           let window = castToElement(value) {
            return window
        }

        // Fall back to walking up the parent chain.
        var current = element
        for _ in 0..<20 {
            var parentValue: CFTypeRef?
            guard AXUIElementCopyAttributeValue(current, kAXParentAttribute as CFString, &parentValue) == .success,
                  let parent = castToElement(parentValue) else { return nil }
            if role(of: parent) == kAXWindowRole { return parent }
            current = parent
        }
        return nil
    }

    private static func role(of element: AXUIElement) -> String? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &value) == .success else { return nil }
        return value as? String
    }

    private static func castToElement(_ value: CFTypeRef?) -> AXUIElement? {
        guard let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    /// Window origin in AX (top-left) coordinates.
    var position: CGPoint? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXPositionAttribute as CFString, &value) == .success,
              let axValue = value, CFGetTypeID(axValue) == AXValueGetTypeID() else { return nil }
        var point = CGPoint.zero
        guard AXValueGetValue(axValue as! AXValue, .cgPoint, &point) else { return nil }
        return point
    }

    /// Moves and resizes the window to the given frame (AX coordinates).
    /// Position is set again after the size in case the app clamps the size
    /// (e.g. minimum window sizes) and shifts the origin while doing so.
    func setFrame(_ frame: CGRect) {
        setPosition(frame.origin)
        setSize(frame.size)
        setPosition(frame.origin)
    }

    private func setPosition(_ position: CGPoint) {
        var point = position
        guard let value = AXValueCreate(.cgPoint, &point) else { return }
        AXUIElementSetAttributeValue(element, kAXPositionAttribute as CFString, value)
    }

    private func setSize(_ size: CGSize) {
        var size = size
        guard let value = AXValueCreate(.cgSize, &size) else { return }
        AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, value)
    }
}
