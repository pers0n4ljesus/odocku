import AppKit
import OdockuCore
import UniformTypeIdentifiers

/// General › Updates & Data actions: stock save/open panels and alerts around `AppCoordinator`'s settings transfer.
@MainActor
enum SettingsTransfer {
    static func export() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Odocku Settings.json"
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try AppCoordinator.shared.exportSettings().write(to: url, options: .atomic)
        } catch {
            alert("Couldn't export settings", error.localizedDescription)
        }
    }

    static func `import`() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let report = try AppCoordinator.shared.importSettings(Data(contentsOf: url))
            if !report.skipped.isEmpty {
                let keys = report.skipped.map(\.key).joined(separator: ", ")
                alert("Some settings were skipped", "These had unexpected values: \(keys).")
            }
        } catch SettingsStoreError.unsupportedVersion {
            alert("Couldn't import settings", "This file is from a newer version of Odocku.")
        } catch SettingsStoreError.notSettingsFile {
            alert("Couldn't import settings", "This isn't an Odocku settings file.")
        } catch {
            alert("Couldn't import settings", error.localizedDescription)
        }
    }

    static func reset() {
        AppCoordinator.shared.resetSettings()
    }

    private static func alert(_ title: String, _ detail: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = detail
        alert.runModal()
    }
}
