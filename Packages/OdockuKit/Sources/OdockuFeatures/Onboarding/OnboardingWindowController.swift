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
        window = nil  // a fresh guide starts at the first page next time
    }

    private func makeWindow(coordinator: AppCoordinator) -> NSWindow {
        let hosting = NSHostingController(
            rootView: OnboardingView(coordinator: coordinator) { [weak self] in
                self?.window?.close()
            })
        hosting.sizingOptions = []
        let controller = NSViewController()
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView()
            glass.cornerRadius = GlassTokens.Onboarding.cornerRadius
            glass.contentView = hosting.view
            controller.addChild(hosting)
            controller.view = glass
        } else {
            let effect = NSVisualEffectView()
            effect.material = .hudWindow
            effect.blendingMode = .behindWindow
            effect.state = .active
            effect.wantsLayer = true
            effect.layer?.cornerRadius = GlassTokens.Onboarding.cornerRadius
            effect.layer?.masksToBounds = true
            hosting.view.frame = effect.bounds
            hosting.view.autoresizingMask = [.width, .height]
            effect.addSubview(hosting.view)
            controller.addChild(hosting)
            controller.view = effect
        }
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
