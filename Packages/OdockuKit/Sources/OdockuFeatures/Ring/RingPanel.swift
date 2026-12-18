import AppKit

/// Borderless panel that can take key focus (for Esc and preview navigation) without activating Odocku.
final class RingPanel: NSPanel {
    var onCancel: (() -> Void)?
    /// Esc. Defaults to `onCancel`; the controller closes an open stack first.
    var onEscape: (() -> Void)?
    /// Sees every key press first; return true to consume it (preview navigation).
    var onKeyDown: ((NSEvent) -> Bool)?
    /// Sees secondary clicks (right-click, ⌃-click) first; return true to consume them (app context menu).
    var onSecondaryClick: ((NSEvent) -> Bool)?

    /// Sees auxiliary mouse button presses (buttons 3/4) first; return true to consume them (stack Back/Forward).
    var onOtherMouseDown: ((NSEvent) -> Bool)?

    /// Sees scroll-wheel events first; return true to consume them (page changes).
    var onScroll: ((NSEvent) -> Bool)?

    /// Sees pointer moves first (window coordinates, y up); never consumes them (stack menu aim).
    var onMouseMoved: ((NSPoint) -> Void)?

    override func sendEvent(_ event: NSEvent) {
        let isSecondary =
            event.type == .rightMouseDown
            || (event.type == .leftMouseDown && event.modifierFlags.contains(.control))
        if isSecondary, onSecondaryClick?(event) == true { return }
        if event.type == .otherMouseDown, onOtherMouseDown?(event) == true { return }
        if event.type == .mouseMoved { onMouseMoved?(event.locationInWindow) }
        if event.type == .scrollWheel, onScroll?(event) == true { return }
        if event.type == .keyDown, onKeyDown?(event) == true { return }
        super.sendEvent(event)
    }

    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { (onEscape ?? onCancel)?() }
    override func resignKey() {
        super.resignKey()
        onCancel?()
    }
}
