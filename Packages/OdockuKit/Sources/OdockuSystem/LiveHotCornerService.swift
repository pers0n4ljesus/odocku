import AppKit

/// NSEvent mouse-moved monitors (global + local). Installed only while a corner is chosen.
@MainActor
public final class LiveHotCornerService: HotCornerService {
    private var globalMonitor: Any?
    private var localMonitor: Any?

    public init() {}

    public var isRunning: Bool { globalMonitor != nil }

    public func start(onMove: @escaping @MainActor (CGPoint) -> Void) {
        stop()
        // Monitor handlers run on the main thread; assumeIsolated bridges the non-isolated closure type.
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { _ in
            MainActor.assumeIsolated { onMove(NSEvent.mouseLocation) }
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { event in
            MainActor.assumeIsolated { onMove(NSEvent.mouseLocation) }
            return event
        }
    }

    public func stop() {
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        globalMonitor = nil
        localMonitor = nil
    }
}
