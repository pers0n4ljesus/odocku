import OdockuCore
import SwiftUI

/// Settings › Activation (DESIGN.md › Settings › Activation).
struct ActivationSettingsPane: View {
    @AppStorage(SettingsKey.shortcutBehaviour) private var behaviour: ShortcutBehaviour = .default
    @AppStorage(SettingsKey.middleClickTrigger) private var middleClick = true
    @AppStorage(SettingsKey.otherMouseButton) private var otherButton: OtherMouseButton = .default
    @AppStorage(SettingsKey.hotCorner) private var hotCorner: HotCorner = .default
    @AppStorage(SettingsKey.ringAnchor) private var anchor: RingAnchor = .default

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
            Section("Mouse") {
                LabeledContent {
                    Toggle("Middle mouse button", isOn: $middleClick)
                        .labelsHidden()
                } label: {
                    Text("Middle mouse button")
                    Text("Clicking the scroll wheel anywhere opens the ring at the pointer. Needs Accessibility permission.")
                }
                LabeledContent {
                    Picker("Other mouse button", selection: $otherButton) {
                        ForEach(OtherMouseButton.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                    .labelsHidden()
                    .fixedSize()
                } label: {
                    Text("Other mouse button")
                    Text("Use mouse button 4 or 5 instead, for mice without a middle click.")
                }
                LabeledContent {
                    Picker("Hot corner", selection: $hotCorner) {
                        ForEach(HotCorner.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                    .labelsHidden()
                    .fixedSize()
                } label: {
                    Text("Hot corner")
                    Text("Moving the pointer into a screen corner opens the ring.")
                }
            }
            Section("Placement") {
                LabeledContent {
                    Picker("Open ring at", selection: $anchor) {
                        ForEach(RingAnchor.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                    .labelsHidden()
                    .fixedSize()
                } label: {
                    Text("Open ring at")
                    Text("At the pointer (fastest reach), or the centre of the screen the pointer is on.")
                }
            }
            DisabledAppsSection()
        }
        .formStyle(.grouped)
        .navigationTitle("Activation")
    }
}
