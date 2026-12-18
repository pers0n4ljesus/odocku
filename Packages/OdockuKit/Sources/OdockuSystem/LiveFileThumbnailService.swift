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
        if let task = inFlight[key] { return await task.value }
        let task = Task { await self.generate(url: url, maxPoints: maxPoints, scale: scale) }
        inFlight[key] = task
        let image = await task.value
        guard activeSession == requested else { return nil }  // ring closed meanwhile: don't cache or deliver
        inFlight[key] = nil
        if let image { store(image, for: key) }
        return image
    }

    public func endSession(_ ended: Int) {
        _ = advance(to: ended + 1)
    }

    /// Moves to `requested` if newer (clearing the previous session's cache and cancelling work). False if stale.
    private func advance(to requested: Int) -> Bool {
        if requested < activeSession { return false }
        if requested > activeSession {
            activeSession = requested
            inFlight.values.forEach { $0.cancel() }
            inFlight = [:]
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
