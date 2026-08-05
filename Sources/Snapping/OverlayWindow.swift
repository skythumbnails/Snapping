import AppKit

/// Translucent rounded rectangle that previews where the window will land.
final class OverlayWindow {
    private let window: NSWindow
    private var isVisible = false

    init() {
        window = NSWindow(
            contentRect: .zero,
            styleMask: .borderless,
            backing: .buffered,
            defer: true
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle]
        window.isReleasedWhenClosed = false

        let view = NSView()
        view.wantsLayer = true
        let accent = NSColor.controlAccentColor
        view.layer?.backgroundColor = accent.withAlphaComponent(0.18).cgColor
        view.layer?.borderColor = accent.withAlphaComponent(0.6).cgColor
        view.layer?.borderWidth = 2
        view.layer?.cornerRadius = 10
        view.layer?.cornerCurve = .continuous
        window.contentView = view
    }

    func show(frame: NSRect) {
        let inset = frame.insetBy(dx: 3, dy: 3)
        if !isVisible {
            window.setFrame(inset, display: true)
            window.alphaValue = 0
            window.orderFrontRegardless()
            isVisible = true
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.12
                window.animator().alphaValue = 1
            }
        } else {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.15
                ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
                window.animator().setFrame(inset, display: true)
            }
        }
    }

    func hide() {
        guard isVisible else { return }
        isVisible = false
        window.orderOut(nil)
    }
}
