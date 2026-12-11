import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Owns the welcome guide window: AppKit-hosted like Settings, on a Liquid Glass background.
/// Closing, Skip for now and Done all mark the guide as seen.
@MainActor
final class OnboardingWindowController: NSObject, NSWindowDelegate {
    private var window: NSWindow?

    func show(coordinator: AppCoordinator) {
        let window = window ?? makeWindow(coordinator: coordinator)
        self.window = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        UserDefaults.standard.set(true, forKey: SettingsKey.onboardingSeen)
        window = nil // a fresh guide starts at the first page next time
    }

    private func makeWindow(coordinator: AppCoordinator) -> NSWindow {
        let hosting = NSHostingController(rootView: OnboardingView(coordinator: coordinator) { [weak self] in
            self?.window?.close()
        })
        hosting.sizingOptions = []
        let glass = NSGlassEffectView()
        glass.cornerRadius = GlassTokens.Onboarding.cornerRadius
        glass.contentView = hosting.view
        let controller = NSViewController()
        controller.view = glass
        let window = NSWindow(contentViewController: controller)
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.standardWindowButton(.miniaturizeButton)?.isHidden = true
        window.standardWindowButton(.zoomButton)?.isHidden = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.setContentSize(GlassTokens.Onboarding.windowSize)
        window.center()
        return window
    }
}
