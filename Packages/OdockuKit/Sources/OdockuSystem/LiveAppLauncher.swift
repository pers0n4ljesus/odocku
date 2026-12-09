import AppKit
import OdockuCore
import os

@MainActor
public struct LiveAppLauncher: AppLauncher {
    private nonisolated static let log = Logger(subsystem: "app.odocku", category: "launch")

    public init() {}

    public func open(_ item: AppItem) {
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: item.id).first
        guard let url = item.url ?? running?.bundleURL else {
            Self.log.error("No URL to open for \(item.id, privacy: .public)")
            NSSound.beep()
            return
        }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { _, error in
            guard let error else { return }
            Self.log.error("Failed to open \(item.id, privacy: .public): \(error.localizedDescription, privacy: .public)")
            Task { @MainActor in NSSound.beep() }
        }
    }

    public func open(_ target: InnerTarget) {
        switch target {
        case .app(let url):
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            NSWorkspace.shared.openApplication(at: url, configuration: configuration) { _, error in
                guard let error else { return }
                Self.log.error("Failed to open \(url.path, privacy: .public): \(error.localizedDescription, privacy: .public)")
                Task { @MainActor in NSSound.beep() }
            }
        case .folder(let url):
            guard NSWorkspace.shared.open(url) else {
                Self.log.error("Failed to open folder \(url.path, privacy: .public)")
                NSSound.beep()
                return
            }
        case .settings, .unavailable:
            break  // Settings is opened by the ring's view, not the launcher.
        }
    }
}
