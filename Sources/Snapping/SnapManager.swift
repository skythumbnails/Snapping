import AppKit
import QuartzCore

/// Watches global mouse events, detects when the user is dragging a window,
/// previews the snap zone under the cursor, and applies it on release.
final class SnapManager {
    private var monitors: [Any] = []
    private let overlay = OverlayWindow()

    private var downPoint: NSPoint = .zero
    private var didLookUpWindow = false
    private var draggedWindow: AccessibilityWindow?
    private var initialWindowPosition: CGPoint?
    private var dragConfirmed = false
    private var lastPositionCheck: CFTimeInterval = 0
    private var targetFrame: NSRect?

    var isRunning: Bool { !monitors.isEmpty }

    func start() {
        guard monitors.isEmpty else { return }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown, handler: { [weak self] _ in
            self?.mouseDown()
        }) { monitors.append(m) }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDragged, handler: { [weak self] _ in
            self?.mouseDragged()
        }) { monitors.append(m) }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseUp, handler: { [weak self] _ in
            self?.mouseUp()
        }) { monitors.append(m) }
    }

    func stop() {
        monitors.forEach { NSEvent.removeMonitor($0) }
        monitors.removeAll()
        reset()
    }

    private func mouseDown() {
        reset()
        downPoint = NSEvent.mouseLocation
    }

    private func mouseDragged() {
        let point = NSEvent.mouseLocation

        if !didLookUpWindow {
            guard hypot(point.x - downPoint.x, point.y - downPoint.y) > 6 else { return }
            didLookUpWindow = true
            draggedWindow = AccessibilityWindow(atAXPoint: Coordinates.axPoint(fromCocoa: downPoint))
            initialWindowPosition = draggedWindow?.position
        }

        guard let draggedWindow, let initialWindowPosition else { return }

        // A drag only counts as a window drag if the window is actually moving
        // with the mouse (rules out text selection, scrollbars, etc.). Polling
        // is throttled because reading AX attributes has real cost.
        if !dragConfirmed {
            let now = CACurrentMediaTime()
            guard now - lastPositionCheck > 0.08 else { return }
            lastPositionCheck = now
            guard let current = draggedWindow.position,
                  abs(current.x - initialWindowPosition.x) > 1 || abs(current.y - initialWindowPosition.y) > 1
            else { return }
            dragConfirmed = true
        }

        if let (_, frame) = SnapZone.target(at: point) {
            if frame != targetFrame {
                targetFrame = frame
                overlay.show(frame: frame)
            }
        } else if targetFrame != nil {
            targetFrame = nil
            overlay.hide()
        }
    }

    private func mouseUp() {
        defer { reset() }
        guard dragConfirmed, let draggedWindow, let targetFrame else { return }
        draggedWindow.setFrame(Coordinates.axRect(fromCocoa: targetFrame))
    }

    private func reset() {
        overlay.hide()
        didLookUpWindow = false
        draggedWindow = nil
        initialWindowPosition = nil
        dragConfirmed = false
        lastPositionCheck = 0
        targetFrame = nil
    }
}
