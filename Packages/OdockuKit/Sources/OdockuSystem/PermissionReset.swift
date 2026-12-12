import Foundation
import OdockuCore
import os

/// Clears Odocku's own row for one permission with `tccutil reset <service> <bundle id>` (no admin rights needed).
/// Why: macOS stores a grant together with the code signature it was given to. A row from another build (an
/// update from an ad-hoc version, a developer build) still shows as on in System Settings, but it doesn't match
/// this app, so macOS ignores it, never asks again, and switching it off and on doesn't help. Resetting removes
/// it, so the next request shows the system prompt and creates a row for this build.
enum PermissionReset {
    private static let log = Logger(subsystem: "app.odocku", category: "permissions")

    /// Runs off the main thread; returns whether tccutil succeeded.
    @discardableResult
    static func reset(_ kind: PermissionKind, bundleID: String) async -> Bool {
        let service = switch kind {
        case .accessibility: "Accessibility"
        case .screenRecording: "ScreenCapture"
        }
        let ok = await Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/tccutil")
            process.arguments = ["reset", service, bundleID]
            process.standardOutput = FileHandle.nullDevice
            process.standardError = FileHandle.nullDevice
            do {
                try process.run()
                process.waitUntilExit()
                return process.terminationStatus == 0
            } catch {
                return false
            }
        }.value
        log.info("Reset \(service) for \(bundleID): \(ok ? "ok" : "failed")")
        return ok
    }
}
