import OdockuCore
import OdockuDesign
import SwiftUI

/// Settings › General (design: 05-settings-general-ring.png). Launch at login and the update toggle join
/// with their own tasks (M6 / M7).
struct GeneralSettingsPane: View {
    @AppStorage(SettingsKey.showInMenuBar) private var showInMenuBar = true
    @AppStorage(SettingsKey.theme) private var theme: Theme = .system
    @AppStorage(SettingsKey.liquidGlassRing) private var liquidGlass = true
    @AppStorage(SettingsKey.reduceMotion) private var reduceMotion: ReduceMotionChoice = .system
    @State private var confirmingReset = false

    var body: some View {
        Form {
            Section {
                Toggle("Show in menu bar", isOn: $showInMenuBar)
            } header: {
                Text("Startup")
            } footer: {
                if !showInMenuBar { Text("Open Settings from the ring's gear.") }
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
                Toggle("Liquid Glass ring", isOn: $liquidGlass)
                Picker("Reduce motion", selection: $reduceMotion) {
                    ForEach(ReduceMotionChoice.allCases, id: \.self) { Text($0.displayName).tag($0) }
                }
            } header: {
                Text("Appearance")
            } footer: {
                if !liquidGlass { Text("Off uses solid backgrounds, which are faster.") }
            }
            Section("Updates & Data") {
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
