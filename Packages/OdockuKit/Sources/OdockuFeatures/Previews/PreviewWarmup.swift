import Foundation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Warms window previews while the ring opens, so hovering an app shows them at once: lists the windows of
/// every running app on the ring (yielding between apps so hover stays responsive) and prefetches their
/// thumbnails into the session cache. One burst per opening; nothing runs while the ring is closed.
@MainActor
final class PreviewWarmup {
    private let windowService: any WindowService
    private let thumbnailService: any ThumbnailService
    /// Window lists for this opening, by pid.
    private var cache: [Int32: [WindowInfo]] = [:]
    private var task: Task<Void, Never>?

    init(windowService: any WindowService, thumbnailService: any ThumbnailService) {
        self.windowService = windowService
        self.thumbnailService = thumbnailService
    }

    func start(apps: [AppItem], session: Int, scale: Double) {
        reset()
        let service = thumbnailService
        task = Task { [weak self] in
            // Let the open animation run first: AX listing is main-thread work.
            try? await Task.sleep(for: .seconds(GlassTokens.Motion.openDuration))
            var all: [WindowInfo] = []
            for app in apps {
                guard !Task.isCancelled, let self else { return }
                if let pid = AppMonitor.pid(for: app) { all += self.windows(pid: pid) }
                await Task.yield()
            }
            guard !Task.isCancelled else { return }
            await service.prefetch(
                all.filter { !$0.isMinimized }, maxPoints: PreviewMetrics.thumbnailMaxPoints, scale: scale,
                session: session)
        }
    }

    /// The app's windows, listed once per opening.
    func windows(pid: Int32) -> [WindowInfo] {
        if let cached = cache[pid] { return cached }
        let windows = windowService.windows(forPID: pid)
        cache[pid] = windows
        return windows
    }

    func reset() {
        task?.cancel()
        task = nil
        cache = [:]
    }
}
