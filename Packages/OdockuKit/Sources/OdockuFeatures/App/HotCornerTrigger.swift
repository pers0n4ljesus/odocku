import AppKit
import OdockuCore
import OdockuSystem

/// Opens the ring when the pointer reaches the chosen screen corner. Monitors exist only while a corner is set.
@MainActor
final class HotCornerTrigger {
    private let service: HotCornerService = LiveHotCornerService()
    private var detector = HotCornerDetector()
    private var observer: NSObjectProtocol?
    private let open: @MainActor () -> Void
    private let isRingVisible: @MainActor () -> Bool

    init(open: @escaping @MainActor () -> Void, isRingVisible: @escaping @MainActor () -> Bool) {
        self.open = open
        self.isRingVisible = isRingVisible
    }

    func start() {
        update()
        // Fires for any default; `update()` only acts when the running state needs to change.
        observer = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
    }

    func stop() {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        service.stop()
        detector.reset()
    }

    private func update() {
        let wanted = HotCorner.load() != .none
        guard wanted != service.isRunning else { return }
        if wanted {
            detector.reset()
            service.start { [weak self] in self?.handleMove($0) }
        } else {
            service.stop()
            detector.reset()
        }
    }

    private func handleMove(_ pointer: CGPoint) {
        let fired = detector.update(
            pointer: pointer, corner: HotCorner.load(), screens: NSScreen.screens.map(\.frame))
        guard fired, !isRingVisible() else { return }
        let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        if let front, MouseTriggerPolicy(defaults: .standard).disabledBundleIDs.contains(front) { return }
        open()
    }
}
