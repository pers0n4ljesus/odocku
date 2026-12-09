import AppKit
import ApplicationServices
import OdockuCore

@MainActor
public final class LiveWindowService: WindowService {
    public init() {}

    public func windows(forPID pid: Int32) -> [WindowInfo] {
        guard AXIsProcessTrusted(), let app = NSRunningApplication(processIdentifier: pid) else { return [] }
        return list(app, cgRecords: Self.cgRecordsByPID())
    }

    public func minimizedWindows() -> [WindowInfo] {
        guard AXIsProcessTrusted() else { return [] }
        let records = Self.cgRecordsByPID()
        // Only ask AX (up to the timeout per call) of apps that have an off-screen normal window:
        // minimised windows are listed by CG as off-screen, so the rest can't have any.
        return NSWorkspace.shared.runningApplications
            .filter { app in
                app.activationPolicy == .regular
                    && (records[app.processIdentifier] ?? []).contains { $0.layer == 0 && !$0.isOnScreen }
            }
            .flatMap { list($0, cgRecords: records).filter(\.isMinimized) }
    }

    public func focus(_ window: WindowInfo) -> Bool {
        guard AXIsProcessTrusted(), let app = NSRunningApplication(processIdentifier: window.pid) else { return false }
        if app.isHidden { app.unhide() }
        if let entry = AXWindowLookup.entry(for: window) {
            if entry.record.isMinimized { AXWindowLookup.set(entry.element, kAXMinimizedAttribute, false) }
            AXUIElementPerformAction(entry.element, kAXRaiseAction as CFString)
            AXWindowLookup.set(entry.element, kAXMainAttribute, true)
            // Frontmost via AX: unlike opening the app, this sends no reopen event (which would make some
            // apps open a new window while the minimised one is still animating back).
            if AXWindowLookup.set(AXWindowLookup.appElement(pid: window.pid), kAXFrontmostAttribute, true) {
                return true
            }
        }
        // Not listed by AX (another Space): activating lets macOS switch Space per the user's setting.
        // `activate()` from a background agent can be refused (cooperative activation, macOS 14+);
        // opening the running app through NSWorkspace activates it reliably, as AppLauncher does.
        if let url = app.bundleURL {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            NSWorkspace.shared.openApplication(at: url, configuration: configuration)
        } else {
            app.activate()
        }
        return true
    }

    public func minimize(_ window: WindowInfo) -> Bool {
        guard AXIsProcessTrusted(), let entry = AXWindowLookup.entry(for: window) else { return false }
        return AXWindowLookup.set(entry.element, kAXMinimizedAttribute, true)
    }

    public func close(_ window: WindowInfo) -> Bool {
        guard AXIsProcessTrusted(), let entry = AXWindowLookup.entry(for: window),
            let button = AXWindowLookup.attribute(entry.element, kAXCloseButtonAttribute),
            CFGetTypeID(button) == AXUIElementGetTypeID()
        else { return false }
        let closeButton = button as! AXUIElement
        AXUIElementSetMessagingTimeout(closeButton, AXWindowLookup.messagingTimeout)
        return AXUIElementPerformAction(closeButton, kAXPressAction as CFString) == .success
    }

    // MARK: Private

    private func list(_ app: NSRunningApplication, cgRecords: [Int32: [CGWindowRecord]]) -> [WindowInfo] {
        let pid = app.processIdentifier
        guard let cg = cgRecords[pid] else { return [] }
        let appID = app.bundleIdentifier ?? app.bundleURL?.path ?? "pid:\(pid)"
        return WindowListMerger.merge(
            cg: cg, ax: AXWindowLookup.entries(pid: pid).map(\.record), appHidden: app.isHidden,
            appID: appID, appName: app.localizedName ?? appID, pid: pid)
    }

    /// One CG query (front to back, including off-screen windows), grouped by owner pid.
    private static func cgRecordsByPID() -> [Int32: [CGWindowRecord]] {
        let options: CGWindowListOption = [.optionAll, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else { return [:] }
        var result: [Int32: [CGWindowRecord]] = [:]
        let visibleSpaces = SpaceLookup.visibleSpaceIDs()
        for entry in list {
            guard let id = entry[kCGWindowNumber as String] as? UInt32,
                let pid = entry[kCGWindowOwnerPID as String] as? Int32,
                let bounds = entry[kCGWindowBounds as String] as? NSDictionary,
                let rect = CGRect(dictionaryRepresentation: bounds)
            else { continue }
            let layer = entry[kCGWindowLayer as String] as? Int ?? 0
            let isOnScreen = entry[kCGWindowIsOnscreen as String] as? Bool ?? false
            // Space lookups only for off-screen normal windows: on-screen ones need none.
            let spaces = layer == 0 && !isOnScreen ? SpaceLookup.spaces(of: id) : nil
            result[pid, default: []].append(
                CGWindowRecord(
                    id: id,
                    layer: layer,
                    alpha: entry[kCGWindowAlpha as String] as? Double ?? 1,
                    frame: WindowFrame(x: rect.origin.x, y: rect.origin.y, width: rect.width, height: rect.height),
                    title: entry[kCGWindowName as String] as? String,
                    isOnScreen: isOnScreen,
                    isOnAnySpace: spaces.map { !$0.isEmpty },
                    isOnCurrentSpace: spaces.flatMap { ids in visibleSpaces.map { !ids.isDisjoint(with: $0) } }))
        }
        return result
    }
}
