import AppKit
import OdockuCore
import OdockuFeatures
import SwiftUI

@main
struct OdockuApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @AppStorage(SettingsKey.showInMenuBar) private var showInMenuBar = true

    var body: some Scene {
        MenuBarExtra("Odocku", systemImage: "circle.circle", isInserted: $showInMenuBar) {
            MenuBarContent()
        }
        Settings {
            SettingsRootView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        AppCoordinator.shared.start()
    }

    /// Launching Odocku again (Finder, Spotlight) opens Settings, the way to reach it with the menu bar icon off.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        NSApp.activate()
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        AppCoordinator.shared.stop()
    }
}
