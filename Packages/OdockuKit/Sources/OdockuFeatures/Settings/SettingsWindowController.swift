import AppKit
import OdockuDesign
import SwiftUI

/// Owns the Settings window. AppKit-hosted, not a SwiftUI `Settings` scene: macOS 14+ ignores
/// `showSettingsWindow:`, so the scene could only be opened from a live SwiftUI view, never from a relaunch.
@MainActor
final class SettingsWindowController {
    private var window: NSWindow?
    /// The selected pane's name; the first report arrives before the window exists.
    private var paneTitle = "" {
        didSet { window?.title = paneTitle }
    }

    func show() {
        let window = window ?? makeWindow()
        self.window = window
        NSApp.activate() // menu bar app: bring Settings in front of the app the user was in
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let hosting = NSHostingController(rootView: SettingsRootView { [weak self] in self?.paneTitle = $0 })
        // Pane titles and the split view's toolbar reach the window, as they would in a scene.
        hosting.sceneBridgingOptions = [.title, .toolbars]
        hosting.sizingOptions = [.minSize] // the window may grow past the SwiftUI minimum (default pins it there)
        let window = NSWindow(contentViewController: hosting)
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        // One row for traffic lights and pane title, like System Settings.
        window.toolbarStyle = .unified
        window.isReleasedWhenClosed = false
        window.title = paneTitle
        window.setFrameAutosaveName("OdockuSettings")
        if !window.setFrameUsingName("OdockuSettings") {
            window.setContentSize(GlassTokens.Settings.windowSize)
            window.center()
        }
        return window
    }
}
