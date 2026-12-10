import SwiftUI

/// Menu bar extra (design: 06-07-menubar-onboarding.png). Full spec lands in M6.
public struct MenuBarContent: View {
    public init() {}

    public var body: some View {
        let shortcut = AppCoordinator.shared.shortcut
        if let key = shortcut.flatMap(\.keyEquivalent) {
            Button("Open Ring") { AppCoordinator.shared.ring.show() }
                .keyboardShortcut(key, modifiers: shortcut?.eventModifiers ?? [])
        } else {
            Button("Open Ring") { AppCoordinator.shared.ring.show() }
        }
        if let shortcut, !AppCoordinator.shared.hotkeyAvailable {
            Text("\(shortcut.displayString) is taken by another app")
        }
        Toggle("Hide macOS Dock", isOn: Binding(
            get: { AppCoordinator.shared.dockHidden },
            set: { AppCoordinator.shared.setDockHidden($0) }))
        if AppCoordinator.shared.dockGuardNeedsApproval {
            Button("Allow Odocku in Login Items…") { AppCoordinator.shared.openLoginItemsSettings() }
        }
        if !AppCoordinator.shared.permissions.accessibilityGranted {
            Button("Grant Accessibility Access…") { AppCoordinator.shared.permissions.request(.accessibility) }
        }
        Divider()
        Button("Settings…") { AppCoordinator.shared.showSettings() }
            .keyboardShortcut(",", modifiers: .command)
        Divider()
        Button("Quit Odocku") { NSApp.terminate(nil) }
            .keyboardShortcut("q", modifiers: .command)
    }
}
