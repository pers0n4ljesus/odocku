import CoreGraphics
import Foundation
import OdockuCore
import OdockuSystem

/// Asynchronous Quick Look thumbnails for open fan and grid stacks.
extension StackController {
    func endSession(_ ended: Int) {
        let service = fileThumbnails
        Task { await service.endSession(ended) }
    }

    func loadThumbnails(for next: Target, token: Int) {
        let eligible = next.entries.filter {
            thumbnails[$0.url] == nil && StackThumbnailPolicy.shouldThumbnail(item: next.item, entry: $0)
        }
        guard !eligible.isEmpty else { return }
        let service = fileThumbnails
        let maxPoints = Double(S.iconSize * S.hoverScale)
        let scale = self.scale
        let currentSession = session()
        thumbnailTask?.cancel()
        thumbnailTask = Task { [weak self] in
            await withTaskGroup(of: (URL, CGImage?).self) { group in
                var iterator = eligible.makeIterator()
                func addNext() {
                    guard !Task.isCancelled, let entry = iterator.next() else { return }
                    let url = entry.url
                    group.addTask {
                        (
                            url,
                            await service.thumbnail(
                                for: url, maxPoints: maxPoints, scale: scale, session: currentSession)
                        )
                    }
                }
                for _ in 0..<StackThumbnailPolicy.maxConcurrent { addNext() }
                for await (url, image) in group {
                    guard !Task.isCancelled, let self, self.generation == token else {
                        group.cancelAll()
                        return
                    }
                    if let image { self.thumbnails[url] = image }
                    addNext()
                }
            }
        }
    }
}
