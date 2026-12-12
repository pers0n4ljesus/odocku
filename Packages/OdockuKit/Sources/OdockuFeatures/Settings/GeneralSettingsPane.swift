import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// Settings › General (design: 05-settings-general-ring.png). Launch at login reflects `SMAppService` (not a
/// stored setting); the update toggle reflects Sparkle (user decision 2026-12-11), which persists it itself.
struct GeneralSettingsPane: View {
    @AppStorage(SettingsKey.showInMenuBar) private var showInMenuBar = true
    @AppStorage(SettingsKey.theme) private var theme: Theme = .system
    @AppStorage(SettingsKey.ringBackground) private var background: RingBackground = .glass
    @AppStorage(SettingsKey.glassAnimation) private var glassAnimation: GlassAnimation = .fade
    @AppStorage(SettingsKey.dimDesktop) private var dimDesktop = true
    @AppStorage(SettingsKey.reduceMotion) private var reduceMotion: ReduceMotionChoice = .system
    @State private var confirmingReset = false
    private var loginItem: LiveLoginItemService { AppCoordinator.shared.loginItem }

    var body: some View {
        Form {
            Section {
                Toggle(
                    "Launch at login",
                    isOn: Binding(get: { loginItem.status.isOn }, set: { loginItem.setEnabled($0) }))
                Toggle("Show menu bar icon", isOn: $showInMenuBar)
            } header: {
                Text("Startup")
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    if let note = loginItem.status.footer {
                        Text(note)
                        Button("Open Login Items") { loginItem.openSettings() }
                    }
                    if !showInMenuBar { Text("Open Settings from the ring's gear, or open Odocku again from Applications.") }
                }
            }
            Section {
                LabeledContent("Theme") {
                    Picker("Theme", selection: $theme) {
                        ForEach(Theme.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                }
                Picker("Reduce motion", selection: $reduceMotion) {
                    ForEach(ReduceMotionChoice.allCases, id: \.self) { Text($0.displayName).tag($0) }
                }
            } header: {
                Text("Appearance")
            }
            RingAppearanceSection(background: $background, glassAnimation: $glassAnimation, dimDesktop: $dimDesktop)
            PermissionsSection()
            Section("Updates & Data") {
                if let updater = AppCoordinator.shared.updater {
                    Toggle(
                        "Check for updates automatically",
                        isOn: Binding(
                            get: { updater.automaticallyChecksForUpdates },
                            set: { updater.automaticallyChecksForUpdates = $0 }))
                }
                LabeledContent("Settings") {
                    HStack {
                        Button("Export…") { SettingsTransfer.export() }
                        Button("Import…") { SettingsTransfer.import() }
                        Button("Reset…", role: .destructive) { confirmingReset = true }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("General")
        .onChange(of: theme) { _, new in new.apply() }
        .confirmationDialog("Reset all settings?", isPresented: $confirmingReset) {
            Button("Reset", role: .destructive) { SettingsTransfer.reset() }
        } message: {
            Text("Pinned apps are kept and the macOS Dock comes back.")
        }
    }
}
