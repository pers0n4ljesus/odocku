import AppKit
import OdockuDesign

/// Full-screen tint behind the ring (General › Dim the desktop). Its own window, drawn as a plain background
/// colour with no content, so the window server fills it and it costs the app no measurable memory (unlike
/// the ring's panel, which renders in-process). Faded with the window alpha; a click on it closes the ring and
/// is not passed on to the app underneath, as the old scrim did.
final class RingDimPanel: NSPanel {
    var onClick: (() -> Void)?

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        isOpaque = false
        backgroundColor = GlassTokens.Color.dim
        hasShadow = false
        level = .popUpMenu  // ordered in before the ring's panel, so it stays underneath
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
    }

    /// Covers `screenFrame` (global, y up) at alpha 0, ready to fade in.
    func show(on screenFrame: CGRect) {
        setFrame(screenFrame, display: false)
        alphaValue = 0
        orderFrontRegardless()
    }

    override var canBecomeKey: Bool { false }  // the ring's panel keeps key focus (Esc, arrows)

    override func mouseDown(with event: NSEvent) {
        onClick?()
    }

    override func rightMouseDown(with event: NSEvent) {
        onClick?()
    }
}
