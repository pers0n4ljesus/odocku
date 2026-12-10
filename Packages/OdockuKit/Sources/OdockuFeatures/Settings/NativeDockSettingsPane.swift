import AppKit
import OdockuCore
import SwiftUI

/// Settings › Native Dock (DESIGN.md › Settings › Native Dock). Dock options live in macOS prefs:
/// read when the pane appears or the window regains focus, written (diffed) on every change.
struct NativeDockSettingsPane: View {
    @AppStorage(SettingsKey.syncWithMacDock) private var syncWithMacDock = true
    @State private var options = DockOptions()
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
            Section("Dock options (system-wide)") {
                Picker("Minimise windows using", selection: $options.minimizeEffect) {
                    Text("Genie").tag(MinimizeEffect.genie)
                    Text("Scale").tag(MinimizeEffect.scale)
                }
                .pickerStyle(.segmented)
                .fixedSize()
                Picker("Double-click a window's title bar to", selection: $options.titleBarDoubleClick) {
                    Text("Fill").tag(TitleBarDoubleClick.fill)
                    Text("Zoom").tag(TitleBarDoubleClick.zoom)
                    Text("Minimise").tag(TitleBarDoubleClick.minimize)
                    Text("Do Nothing").tag(TitleBarDoubleClick.nothing)
                }
                Toggle("Minimise windows into app icon", isOn: $options.minimizeToApplication)
                Toggle("Suggested & recent apps in macOS Dock", isOn: $options.showRecents)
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
        .onAppear(perform: reload)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in reload() }
        .onChange(of: options) { _, new in coordinator.dockOptions.apply(new) }  // no-op when equal to the live prefs
    }

    private func reload() { options = coordinator.dockOptions.read() }
}
