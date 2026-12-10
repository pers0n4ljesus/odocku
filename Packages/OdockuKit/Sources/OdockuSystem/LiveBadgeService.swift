import AppKit
import ApplicationServices
import OdockuCore

/// Reads each Dock app tile's `AXStatusLabel` (undocumented but stable) through Accessibility. Never prompts, never throws.
public struct LiveBadgeService: BadgeService {
    private static let messagingTimeout: Float = 0.25
    private static let statusLabel = "AXStatusLabel"
    private static let appTileSubrole = "AXApplicationDockItem"
    /// Whole-pass budget, so a slow Dock can't keep a read running long after the ring closed.
    private static let passBudget: TimeInterval = 0.5

    public init() {}

    public func badges() -> [URL: String] {
        guard AXIsProcessTrusted(),
            let dock = NSRunningApplication.runningApplications(withBundleIdentifier: DockProcess.bundleID).first
        else { return [:] }
        let root = AXUIElementCreateApplication(dock.processIdentifier)
        AXUIElementSetMessagingTimeout(root, Self.messagingTimeout)
        let deadline = Date().addingTimeInterval(Self.passBudget)
        var result: [URL: String] = [:]
        for list in Self.children(of: root) {
            for tile in Self.children(of: list) {
                if Task.isCancelled || Date() > deadline { return result }
                // Label first: most tiles have none, so this is usually the only call per tile.
                guard let label = DockBadge.normalize(Self.value(tile, Self.statusLabel) as? String),
                    Self.value(tile, kAXSubroleAttribute) as? String == Self.appTileSubrole,
                    let url = Self.value(tile, kAXURLAttribute) as? URL
                else { continue }
                result[url] = label
            }
        }
        return result
    }

    private static func children(of element: AXUIElement) -> [AXUIElement] {
        value(element, kAXChildrenAttribute) as? [AXUIElement] ?? []
    }

    private static func value(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
        AXUIElementSetMessagingTimeout(element, messagingTimeout)
        var out: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, name as CFString, &out) == .success ? out : nil
    }
}
