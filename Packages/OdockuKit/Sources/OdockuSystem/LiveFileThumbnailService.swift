import CoreGraphics
import Foundation
import OdockuCore
import QuickLookThumbnailing
import os

/// `QuickLookThumbnailing`-backed `FileThumbnailService` with a bounded per-session LRU cache.
public actor LiveFileThumbnailService: FileThumbnailService {
    /// Wraps a configured, immutable `QLThumbnailGenerator.Request` so `withTaskCancellationHandler` can cancel it.
    /// `QLThumbnailGenerator.Request` is not mutated after wrapping and `QLThumbnailGenerator.shared.cancel(_:)` is thread-safe.
    private final class RequestBox: @unchecked Sendable {
        let request: QLThumbnailGenerator.Request
        init(_ request: QLThumbnailGenerator.Request) { self.request = request }
    }

    private let log = Logger(subsystem: "app.odocku", category: "fileThumbnails")
    private var images: [String: CGImage] = [:]
    private var lru = ByteBudgetLRU<String>(budget: StackThumbnailPolicy.cacheByteBudget)
    private var inFlight: [String: Task<CGImage?, Never>] = [:]
    private var waiters: [String: Set<UUID>] = [:]
    /// The current ring session; anything older is stale.
    private var activeSession = 0

    public init() {}

    public func thumbnail(for url: URL, maxPoints: Double, scale: Double, session requested: Int) async -> CGImage? {
        guard advance(to: requested), !Task.isCancelled else { return nil }
        let key = "\(url.path)@\(Int((maxPoints * scale).rounded()))"
        if let image = images[key] {
            lru.touch(key)
            return image
        }
        let task: Task<CGImage?, Never>
        if let existing = inFlight[key] {
            task = existing
        } else {
            let created = Task { await self.generate(url: url, maxPoints: maxPoints, scale: scale) }
            inFlight[key] = created
            task = created
        }
        let waiterID = UUID()
        waiters[key, default: []].insert(waiterID)
        let image = await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            Task { await self.cancelWaiter(waiterID, for: key, task: task) }
        }
        waiters[key]?.remove(waiterID)
        if waiters[key]?.isEmpty == true { waiters[key] = nil }
        guard !Task.isCancelled, activeSession == requested else { return nil }
        if inFlight[key] == task { inFlight[key] = nil }
        if let image { store(image, for: key) }
        return image
    }

    public func endSession(_ ended: Int) {
        _ = advance(to: ended + 1)
    }

    private func cancelWaiter(_ waiterID: UUID, for key: String, task: Task<CGImage?, Never>) {
        guard inFlight[key] == task else { return }
        waiters[key]?.remove(waiterID)
        if waiters[key]?.isEmpty != false {
            waiters[key] = nil
            inFlight[key] = nil
            task.cancel()
        }
    }

    /// Moves to `requested` if newer (clearing the previous session's cache and cancelling work). False if stale.
    private func advance(to requested: Int) -> Bool {
        if requested < activeSession { return false }
        if requested > activeSession {
            activeSession = requested
            inFlight.values.forEach { $0.cancel() }
            inFlight = [:]
            waiters = [:]
            images = [:]
            lru.removeAll()
        }
        return true
    }

    private nonisolated func generate(url: URL, maxPoints: Double, scale: Double) async -> CGImage? {
        let request = QLThumbnailGenerator.Request(
            fileAt: url,
            size: CGSize(width: maxPoints, height: maxPoints),
            scale: scale,
            representationTypes: .thumbnail)
        request.iconMode = false
        let box = RequestBox(request)
        return await withTaskCancellationHandler {
            do {
                let representation = try await QLThumbnailGenerator.shared.generateBestRepresentation(for: box.request)
                guard !Task.isCancelled, representation.type != .icon else { return nil }
                return representation.cgImage
            } catch {
                log.debug("File thumbnail for \(url.lastPathComponent) failed: \(error.localizedDescription)")
                return nil
            }
        } onCancel: {
            QLThumbnailGenerator.shared.cancel(box.request)
        }
    }

    private func store(_ image: CGImage, for key: String) {
        let rawBytes = image.bytesPerRow * image.height
        let cost =
            rawBytes > 0 ? rawBytes : StackThumbnailPolicy.estimatedBytes(width: image.width, height: image.height)
        images[key] = image
        for evicted in lru.insert(key, cost: cost) {
            images[evicted] = nil
        }
    }
}
