import ApplicationServices
import Foundation
import OdockuCore

/// Small AX helpers for windows. `AXUIElement` isn't Sendable, so everything here is main-actor.
@MainActor
enum AXWindowLookup {
    /// Bounds how long an AX call may block on an unresponsive app.
    static let messagingTimeout: Float = 0.25

    struct Entry {
        let element: AXUIElement
        let record: AXWindowRecord
    }

    private typealias GetWindowFn = @convention(c) (AXUIElement, UnsafeMutablePointer<CGWindowID>) -> AXError
    /// Private `_AXUIElementGetWindow`, resolved once; nil if a future macOS drops it (match falls back to title + frame).
    private static let getWindow: GetWindowFn? = {
        guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "_AXUIElementGetWindow") else { return nil } // RTLD_DEFAULT
        return unsafeBitCast(symbol, to: GetWindowFn.self)
    }()

    static func appElement(pid: Int32) -> AXUIElement {
        let element = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(element, messagingTimeout)
        return element
    }

    static func entries(pid: Int32) -> [Entry] {
        let app = appElement(pid: pid)
        guard let windows = attribute(app, kAXWindowsAttribute) as? [AXUIElement] else { return [] }
        return windows.map { window in
            AXUIElementSetMessagingTimeout(window, messagingTimeout)
            return Entry(element: window, record: record(of: window))
        }
    }

    static func entry(for window: WindowInfo) -> Entry? {
        let all = entries(pid: window.pid)
        if let hit = all.first(where: { $0.record.id == window.id }) { return hit }
        return all.first { $0.record.id == nil && $0.record.frame == window.frame && $0.record.title == window.axTitle }
    }

    static func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success ? value : nil
    }

    @discardableResult
    static func set(_ element: AXUIElement, _ name: String, _ value: Bool) -> Bool {
        AXUIElementSetAttributeValue(element, name as CFString, value as CFBoolean) == .success
    }

    private static func record(of window: AXUIElement) -> AXWindowRecord {
        var id: CGWindowID = 0
        let hasID = getWindow.map { $0(window, &id) == .success && id != 0 } ?? false
        return AXWindowRecord(
            id: hasID ? id : nil,
            title: attribute(window, kAXTitleAttribute) as? String ?? "",
            frame: frame(of: window),
            isMinimized: attribute(window, kAXMinimizedAttribute) as? Bool ?? false)
    }

    private static func frame(of window: AXUIElement) -> WindowFrame? {
        var point = CGPoint.zero
        var size = CGSize.zero
        guard let p = attribute(window, kAXPositionAttribute), CFGetTypeID(p) == AXValueGetTypeID(),
              let s = attribute(window, kAXSizeAttribute), CFGetTypeID(s) == AXValueGetTypeID(),
              AXValueGetValue(p as! AXValue, .cgPoint, &point), AXValueGetValue(s as! AXValue, .cgSize, &size)
        else { return nil }
        return WindowFrame(x: point.x, y: point.y, width: size.width, height: size.height)
    }
}
