import AppKit
import Observation
import OdockuFeatures
import Sparkle

/// Sparkle behind `UpdateChecking`. Sparkle persists the auto-check preference itself (user defaults,
/// `SUEnableAutomaticChecks`), so there is no Odocku setting for it. `canCheckForUpdates` is KVO-observed.
@MainActor
@Observable
final class SparkleUpdater: UpdateChecking {
    private let controller: SPUStandardUpdaterController
    /// Held here: Sparkle keeps its user driver delegate weakly.
    private let userDriverDelegate = SparkleUserDriverDelegate()
    private var observation: NSKeyValueObservation?
    private(set) var canCheckForUpdates = false

    var automaticallyChecksForUpdates: Bool {
        get {
            access(keyPath: \.automaticallyChecksForUpdates)
            return controller.updater.automaticallyChecksForUpdates
        }
        set {
            withMutation(keyPath: \.automaticallyChecksForUpdates) {
                controller.updater.automaticallyChecksForUpdates = newValue
            }
        }
    }

    init() {
        controller = SPUStandardUpdaterController(
            startingUpdater: true, updaterDelegate: nil, userDriverDelegate: userDriverDelegate)
        canCheckForUpdates = controller.updater.canCheckForUpdates
        observation = controller.updater.observe(\.canCheckForUpdates, options: [.new]) { [weak self] _, change in
            guard let value = change.newValue else { return }
            Task { @MainActor in self?.canCheckForUpdates = value }
        }
    }

    func checkForUpdates() {
        // LSUIElement app: bring Sparkle's window to the front.
        NSApp.activate()
        controller.checkForUpdates(nil)
    }
}
