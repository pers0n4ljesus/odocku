import AppKit
import OdockuDesign
import SwiftUI

/// Open/close curves for the ring overlay (values in `GlassTokens.Motion`).
/// Reduce Motion doesn't use these: `RingPanelController` fades the whole window instead.
enum RingMotion {
    private typealias M = GlassTokens.Motion

    static var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    static let open = Animation.spring(duration: M.openDuration, bounce: M.openBounce)
    static let close = Animation.easeIn(duration: M.closeDuration)
}
