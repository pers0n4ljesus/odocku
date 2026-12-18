import Foundation
import OdockuCore
import SwiftUI

/// Settings › Ring › Stack Explorer: thumbnail size slider and configurable explorer shortcuts.
struct ExplorerShortcutsSection: View {
    @AppStorage(SettingsKey.stackIconSize) private var iconSize = StackExplorerShortcuts.defaultIconSize

    @State private var back = StackExplorerShortcuts.load(.back)
    @State private var forward = StackExplorerShortcuts.load(.forward)
    @State private var zoomIn = StackExplorerShortcuts.load(.zoomIn)
    @State private var zoomOut = StackExplorerShortcuts.load(.zoomOut)

    var body: some View {
        Section {
            LabeledContent("Thumbnail size") {
                HStack(spacing: 8) {
                    Slider(
                        value: $iconSize,
                        in: StackExplorerShortcuts.minIconSize...StackExplorerShortcuts.maxIconSize,
                        step: StackExplorerShortcuts.iconSizeStep
                    )
                    .frame(width: 180)
                    Text("\(Int(StackExplorerShortcuts.clampedIconSize(iconSize))) pt")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .frame(width: 44, alignment: .trailing)
                }
            }
            shortcutRow("Back", kind: .back, combo: back)
            shortcutRow("Forward", kind: .forward, combo: forward)
            shortcutRow("Larger thumbnails", kind: .zoomIn, combo: zoomIn)
            shortcutRow("Smaller thumbnails", kind: .zoomOut, combo: zoomOut)
        } header: {
            Text("Stack Explorer")
        } footer: {
            Text(
                "Finder shortcuts (⌘[, ⌘], ⌘↑, ⌘↓, ⌘+, ⌘−, ⌘0) and mouse Back/Forward buttons also work inside open folders."
            )
        }
        .onAppear(perform: reloadShortcuts)
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            reloadShortcuts()
        }
    }

    private func shortcutRow(_ title: String, kind: StackExplorerShortcutKind, combo: KeyCombo) -> some View {
        LabeledContent(title) {
            ComboRecorder(
                combo: combo,
                defaultCombo: StackExplorerShortcuts.defaultCombo(for: kind)
            ) { next in
                StackExplorerShortcuts.save(next, for: kind)
                reloadShortcuts()
            }
        }
    }

    private func reloadShortcuts() {
        back = StackExplorerShortcuts.load(.back)
        forward = StackExplorerShortcuts.load(.forward)
        zoomIn = StackExplorerShortcuts.load(.zoomIn)
        zoomOut = StackExplorerShortcuts.load(.zoomOut)
    }
}
