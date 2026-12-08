import OdockuCore
import SwiftUI

/// Settings › Activation (DESIGN.md › Settings › Activation).
struct ActivationSettingsPane: View {
    @AppStorage(SettingsKey.shortcutBehaviour) private var behaviour: ShortcutBehaviour = .default

    var body: some View {
        Form {
            Section("Keyboard") {
                LabeledContent {
                    ShortcutRecorder()
                } label: {
                    Text("Shortcut")
                    Text("Opens the ring from anywhere.")
                }
                LabeledContent {
                    Picker("Shortcut behaviour", selection: $behaviour) {
                        ForEach(ShortcutBehaviour.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                } label: {
                    Text("Shortcut behaviour")
                    Text("Toggle: press to open, press again to close. Hold: ring shows while held; releasing launches the hovered app.")
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Activation")
    }
}
