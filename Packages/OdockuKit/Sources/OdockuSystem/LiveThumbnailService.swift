import CoreGraphics
import Foundation
import OdockuCore
import ScreenCaptureKit
import os

/// ScreenCaptureKit-backed `ThumbnailService`. SCWindow / SCShareableContent stay inside the actor.
public actor LiveThumbnailService: ThumbnailService {
    private struct Key: Hashable, Sendable {
        let windowID: UInt32
        let bucket: Int
    }

    /// Bytes of decoded thumbnails kept per ring session (LRU), well inside the 90 MB ring-open budget.
    static let cacheByteBudget = 24 * 1024 * 1024
    /// Captures running at once during `prefetch`.
    static let maxConcurrentCaptures = 4
    /// `SCShareableContent` fetches per session: the first, plus one refetch for a window opened since.
    private static let maxFetchesPerSession = 2

    private let log = Logger(subsystem: "app.odocku", category: "thumbnails")
    private var images: [Key: CGImage] = [:]
    private var lru = ByteBudgetLRU<Key>(budget: cacheByteBudget)
    private var inFlight: [Key: Task<CGImage?, Never>] = [:]
    private var windowsByID: [UInt32: SCWindow]?
    /// The in-flight `SCShareableContent` fetch (tens of ms), shared by concurrent captures.
    private var contentFetch: Task<Void, Error>?
    private var fetchCount = 0
    /// The current ring session; anything older is stale.
    private var session = 0

    public init() {}

    public func thumbnail(
        for window: WindowInfo, maxPoints: (width: Double, height: Double), scale: Double, session requested: Int
    ) async -> CGImage? {
        guard advance(to: requested), !Task.isCancelled, !window.isMinimized, CGPreflightScreenCaptureAccess()
        else { return nil }
        let size = ThumbnailSizing.pixelSize(window: window.frame, maxPoints: maxPoints, scale: scale)
        let key = Key(windowID: window.id, bucket: ThumbnailSizing.bucket(for: size))
        if let image = images[key] {
            lru.touch(key)
            return image
        }
        if let task = inFlight[key] { return await task.value }
        let task = Task { await self.capture(window.id, maxPoints: maxPoints, scale: scale) }
        inFlight[key] = task
        let image = await task.value
        guard session == requested else { return image } // the ring closed meanwhile: don't cache
        inFlight[key] = nil
        if let image { store(image, for: key) }
        return image
    }

    public func prefetch(
        _ windows: [WindowInfo], maxPoints: (width: Double, height: Double), scale: Double, session requested: Int
    ) async {
        guard advance(to: requested) else { return }
        await withTaskGroup(of: Void.self) { group in
            var iterator = windows.makeIterator()
            func addNext() {
                // Stop feeding captures once the ring has closed.
                guard session == requested, !Task.isCancelled, let next = iterator.next() else { return }
                group.addTask {
                    _ = await self.thumbnail(for: next, maxPoints: maxPoints, scale: scale, session: requested)
                }
            }
            for _ in 0..<Self.maxConcurrentCaptures { addNext() }
            while await group.next() != nil { addNext() }
        }
    }

    public func endSession(_ ended: Int) {
        _ = advance(to: ended + 1)
    }

    /// Moves to `requested` if it is newer (dropping the old session's state). False if `requested` is stale.
    private func advance(to requested: Int) -> Bool {
        if requested < session { return false }
        if requested > session {
            session = requested
            inFlight.values.forEach { $0.cancel() }
            inFlight = [:]
            images = [:]
            lru.removeAll()
            windowsByID = nil
            contentFetch?.cancel()
            contentFetch = nil
            fetchCount = 0
        }
        return true
    }

    // MARK: - Capture

    private func capture(_ id: UInt32, maxPoints: (width: Double, height: Double), scale: Double) async -> CGImage? {
        do {
            guard let scWindow = try await scWindow(id), !Task.isCancelled else { return nil }
            // Size from SCK's own frame so the aspect ratio matches what it captures.
            let frame = scWindow.frame
            let size = ThumbnailSizing.pixelSize(
                window: WindowFrame(x: frame.minX, y: frame.minY, width: frame.width, height: frame.height),
                maxPoints: maxPoints, scale: scale)
            let config = SCStreamConfiguration()
            config.width = size.width
            config.height = size.height
            config.scalesToFit = true
            config.preservesAspectRatio = true
            config.showsCursor = false
            config.ignoreShadowsSingleWindow = true
            config.capturesAudio = false
            let filter = SCContentFilter(desktopIndependentWindow: scWindow)
            return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
        } catch {
            log.debug("Capture of window \(id) failed: \(error.localizedDescription)")
            return nil
        }
    }

    /// Looks the window up in this session's shareable content, refetching once if it opened since.
    private func scWindow(_ id: UInt32) async throws -> SCWindow? {
        if let fetch = contentFetch { try await fetch.value } // join a fetch already running
        if let found = windowsByID?[id] { return found }
        guard fetchCount < Self.maxFetchesPerSession else { return nil }
        try await refreshContent()
        return windowsByID?[id]
    }

    private func refreshContent() async throws {
        if let fetch = contentFetch { return try await fetch.value }
        fetchCount += 1
        let startedIn = session
        let fetch = Task {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
            guard startedIn == self.session else { return }
            self.windowsByID = Dictionary(
                content.windows.map { ($0.windowID, $0) }, uniquingKeysWith: { first, _ in first })
        }
        contentFetch = fetch
        defer { if startedIn == session { contentFetch = nil } }
        try await fetch.value
    }

    // MARK: - Cache

    private func store(_ image: CGImage, for key: Key) {
        images[key] = image
        for evicted in lru.insert(key, cost: image.bytesPerRow * image.height) {
            images[evicted] = nil
        }
    }
}
