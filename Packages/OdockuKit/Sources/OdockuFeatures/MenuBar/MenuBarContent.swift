import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Menu bar extra, stock menu style (design: 06-07-menubar-onboarding.png, right side).
/// Order: header (icon, name, Dock status) · Open Ring · Hide macOS Dock, Middle-click opens ring (+ conditional
/// permission warnings) · Settings… · Quit. "Edit Ring Items…" is dropped: the ring is edited by drag.
public struct MenuBarContent: View {
    @AppStorage(SettingsKey.middleClickTrigger) private var middleClick = true

    public init() {}

    public var body: some View {
        let coordinator = AppCoordinator.shared
        // Non-actionable header: a disabled item whose label carries icon, title and subtitle.
        Button {} label: {
            Text("Odocku")
            Text(coordinator.dockHidden ? "Native Dock hidden" : "Native Dock shown")
            Image(nsImage: Self.headerIcon)
        }
        .disabled(true)
        Divider()
        let shortcut = coordinator.shortcut
        if let key = shortcut.flatMap(\.keyEquivalent) {
            Button("Open Ring") { coordinator.ring.show() }
                .keyboardShortcut(key, modifiers: shortcut?.eventModifiers ?? [])
        } else {
            Button("Open Ring") { coordinator.ring.show() }
        }
        if let shortcut, !coordinator.hotkeyAvailable {
            Text("\(shortcut.displayString) is taken by another app")
        }
        Divider()
        Toggle("Hide macOS Dock", isOn: Binding(
            get: { coordinator.dockHidden },
            set: { coordinator.setDockHidden($0) }))
        // The mouse tap reads this default on every click, so the toggle applies immediately (as in Settings › Activation).
        Toggle("Middle-click opens ring", isOn: $middleClick)
        if coordinator.dockGuardNeedsApproval {
            Button("Allow Odocku in Login Items…") { coordinator.openLoginItemsSettings() }
        }
        if !coordinator.permissions.accessibilityGranted {
            Button("Grant Accessibility Access…") { coordinator.permissions.request(.accessibility) }
        }
        Divider()
        Button("Settings…") { coordinator.showSettings() }
            .keyboardShortcut(",", modifiers: .command)
        Divider()
        Button("Quit Odocku") { NSApp.terminate(nil) }
            .keyboardShortcut("q", modifiers: .command)
    }

    private static var headerIcon: NSImage {
        let size = NSSize(width: GlassTokens.MenuBar.headerIconSize, height: GlassTokens.MenuBar.headerIconSize)
        let icon = (NSApp.applicationIconImage.copy() as? NSImage) ?? NSImage()
        icon.size = size
        return icon
    }
}
