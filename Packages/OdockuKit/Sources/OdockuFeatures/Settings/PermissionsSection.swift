import OdockuCore
import OdockuSystem
import SwiftUI

/// Settings › General › Permissions: what Odocku is allowed to do right now, and a way to fix what isn't.
/// Statuses are live (`LivePermissions` refreshes on app activation and on Accessibility changes).
struct PermissionsSection: View {
    private var coordinator: AppCoordinator { .shared }
    private var permissions: LivePermissions { coordinator.permissions }

    var body: some View {
        Section {
            ForEach(PermissionKind.allCases, id: \.self) { kind in
                row(kind.displayName, purpose: kind.purpose, granted: permissions.isGranted(kind)) {
                    permissions.request(kind)
                }
            }
            if coordinator.dockHidden {
                row(
                    "Dock helper", purpose: "Brings the Dock back if Odocku quits",
                    granted: !coordinator.dockGuardNeedsApproval
                ) {
                    coordinator.openLoginItemsSettings()
                }
            }
        } header: {
            Text("Permissions")
        } footer: {
            if !permissions.accessibilityGranted {
                Text(
                    "Already on in System Settings? That entry belongs to another version of Odocku, so macOS "
                        + "ignores it. Grant… clears it and asks again; then turn Odocku on.")
            }
        }
    }

    private func row(_ title: String, purpose: String, granted: Bool, fix: @escaping () -> Void) -> some View {
        LabeledContent {
            if granted {
                Label {
                    Text("Granted").foregroundStyle(.secondary)
                } icon: {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                }
            } else {
                Button("Grant…", action: fix)
            }
        } label: {
            Text(title)
            Text(purpose)
        }
    }
}

extension PermissionKind {
    /// What the permission is for, in Settings.
    fileprivate var purpose: String {
        switch self {
        case .accessibility: "Middle-click, hold to peek, badges and focusing windows"
        case .screenRecording: "Window thumbnails in previews (optional)"
        }
    }
}
