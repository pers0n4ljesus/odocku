import AppKit
import Sparkle

/// Odocku is a menu bar (LSUIElement) app, so it is never frontmost when a scheduled check finds an update.
/// Opting in to "gentle reminders" and bringing the app forward before Sparkle shows its alert keeps the alert
/// from opening behind other windows. Sparkle calls these on the main thread, hence `@preconcurrency`.
/// Updates are never installed silently (`SUAutomaticallyUpdate` is off): after each ad-hoc update macOS asks
/// for Accessibility and Screen Recording again, so the user should know.
@MainActor
final class SparkleUserDriverDelegate: NSObject, @preconcurrency SPUStandardUserDriverDelegate {
    var supportsGentleScheduledUpdateReminders: Bool { true }

    func standardUserDriverShouldHandleShowingScheduledUpdate(
        _ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool
    ) -> Bool { true }

    func standardUserDriverWillHandleShowingUpdate(
        _ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState
    ) {
        guard handleShowingUpdate else { return }
        NSApp.activate()
    }
}
