import Foundation
import OdockuCore
import OdockuSystem

/// In-place reload for an open stack after drag-and-drop, paste, or trash operations.
extension StackController {
    func reloadCurrent() {
        guard let current = target, !current.permissionDenied else { return }
        let token = generation
        let item = current.item
        let folder = current.folder
        let extraFolders = current.effectiveExtraFolders
        let isAtRoot = current.navigation.isAtRoot
        reloadTask?.cancel()
        reloadTask = Task { [weak self, reader] in
            let result = await Self.readEntries(
                reader: reader, item: item, folder: folder, extraFolders: extraFolders, isAtRoot: isAtRoot)
            guard !Task.isCancelled, let self, self.generation == token,
                let latest = self.target, latest.item == item, latest.folder == folder
            else { return }
            guard case .entries(let entries) = result else { return }
            var updated = self.buildTarget(
                item: latest.item,
                navigation: latest.navigation,
                extraFolders: latest.extraFolders,
                entries: entries,
                style: latest.style,
                slot: (latest.slotCentre, latest.slotHalfExtent),
                platterRadius: self.platterRadius,
                permissionDenied: false
            )
            let maxOffset = max(0, entries.count - updated.visibleCount)
            updated.offset = min(max(latest.offset, 0), maxOffset)
            let validURLs = Set(entries.map(\.url))
            self.thumbnails = self.thumbnails.filter { validURLs.contains($0.key) }
            if let hovered = self.hoveredEntryURL, !validURLs.contains(hovered) {
                self.hoveredEntryURL = nil
            }
            if let ql = self.quickLookEntry {
                if let refreshed = entries.first(where: { $0.url == ql.url }) {
                    self.quickLookEntry = refreshed
                } else {
                    self.closeQuickLook()
                }
            }
            self.refreshClipboardStatus()
            self.onShow(Self.area(of: updated))
            self.target = updated
            if StackThumbnailPolicy.loadEnabled() {
                self.loadThumbnails(for: updated, token: token)
            }
        }
    }

    static func readEntries(
        reader: any FolderContentsReading, item: InnerItem, folder: URL, extraFolders: [URL], isAtRoot: Bool = true
    ) async -> FolderReadResult {
        switch await reader.readResult(of: folder) {
        case .permissionDenied:
            return .permissionDenied
        case .entries(var read):
            if isAtRoot {
                for extra in extraFolders where FileManager.default.fileExists(atPath: extra.path) {
                    if case .entries(let more) = await reader.readResult(of: extra) {
                        let known = Set(read.map(\.url.lastPathComponent))
                        read += more.filter { !known.contains($0.url.lastPathComponent) }
                    }
                }
            }
            return .entries(StackSort.policy(for: item, isAtRoot: isAtRoot).sorted(read))
        }
    }
}
