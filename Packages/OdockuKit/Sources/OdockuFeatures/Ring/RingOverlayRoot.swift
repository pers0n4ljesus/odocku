import SwiftUI

/// Root of the ring panel's single, reused `NSHostingView`. Creating a hosting view costs ~15 ms of the
/// 50 ms first-frame budget, so the controller keeps one and swaps this value instead: the overlay while
/// open, nothing while closed (which releases the SwiftUI tree and its icons just as dropping the view did).
struct RingOverlayRoot: View {
    var overlay: RingOverlayView?
    /// New for every opening, so a ring reopened during its close animation appears (and animates in) afresh.
    var opening = 0

    var body: some View {
        if let overlay { overlay.id(opening) }
    }
}
