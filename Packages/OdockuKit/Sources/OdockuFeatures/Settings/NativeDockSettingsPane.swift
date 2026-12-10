import OdockuCore
import SwiftUI

/// Settings › Native Dock (DESIGN.md › Settings › Native Dock). No mirrored Dock options: System Settings
/// › Desktop & Dock already has them (user decision 2026-12-10).
struct NativeDockSettingsPane: View {
    @AppStorage(SettingsKey.syncWithMacDock) private var syncWithMacDock = true
    @State private var confirmImport = false

    private var coordinator: AppCoordinator { .shared }

    var body: some View {
        Form {
            Section("Replacement") {
                Toggle(
                    "Hide the macOS Dock",
                    isOn: Binding(
                        get: { coordinator.dockHidden },
                        set: { coordinator.setDockHidden($0) }))
                if coordinator.dockGuardNeedsApproval {
                    LabeledContent("Odocku's helper needs approval") {
                        Button("Open Login Items…") { coordinator.openLoginItemsSettings() }
                    }
                }
                Toggle(isOn: .constant(true)) {
                    Label("Fallback if Odocku stops", systemImage: "lock.fill")
                    Text("If Odocku quits or crashes, the native Dock comes back.")
                }
                .disabled(true)
            }
            Section("Items") {
                LabeledContent("Import from macOS Dock") {
                    Button("Import…") { confirmImport = true }
                        .disabled(syncWithMacDock)
                }
                Toggle(
                    "Keep in sync with macOS Dock",
                    isOn: Binding(
                        get: { syncWithMacDock },
                        set: { coordinator.setSyncWithMacDock($0) }))
            }
            Section {
                LabeledContent("Restore native Dock now") {
                    Button("Restore") { coordinator.setDockHidden(false) }
                        .disabled(!coordinator.dockHidden)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Native Dock")
        .confirmationDialog("Replace Odocku's items with the macOS Dock's?", isPresented: $confirmImport) {
            Button("Replace") { coordinator.importFromMacDock() }
        }
    }
}
