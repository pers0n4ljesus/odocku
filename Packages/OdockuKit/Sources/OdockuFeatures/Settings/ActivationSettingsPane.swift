import SwiftUI

/// Settings › Activation (DESIGN.md › Settings › Activation).
struct ActivationSettingsPane: View {
    var body: some View {
        Form {
            Section("Keyboard") {
                LabeledContent {
                    ShortcutRecorder()
                } label: {
                    Text("Shortcut")
                    Text("Opens the ring from anywhere.")
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Activation")
    }
}
