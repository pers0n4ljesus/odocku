import SwiftUI

/// Menu bar extra (design: 06-07-menubar-onboarding.png). Full spec lands in M6.
public struct MenuBarContent: View {
    public init() {}

    public var body: some View {
        Button("Open Ring") { AppCoordinator.shared.ring.show() }
            .keyboardShortcut(.space, modifiers: .option)
        if !AppCoordinator.shared.hotkeyAvailable {
            Text("⌥Space is taken by another app")
        }
        if !AppCoordinator.shared.permissions.accessibilityGranted {
            Button("Grant Accessibility Access…") { AppCoordinator.shared.permissions.request(.accessibility) }
        }
        Divider()
        SettingsLink { Text("Settings…") }
            .keyboardShortcut(",", modifiers: .command)
        Divider()
        Button("Quit Odocku") { NSApp.terminate(nil) }
            .keyboardShortcut("q", modifiers: .command)
    }
}
