import Foundation
import OdockuCore
import OdockuSystem

/// In-place reload for all open stacks after drag-and-drop, paste, trash, or folder creation operations.
extension StackController {
    func reloadAll() {
        let sessionToken = sessionGeneration
        for current in targets where !current.permissionDenied {
            let targetID = current.id
            // Skip stacks with an in-flight navigation/open read so a transfer elsewhere never cancels it.
            guard targetTasks[targetID] == nil else { continue }
            let targetToken = bumpGeneration(for: targetID)
            let item = current.item
            let folder = current.folder
            let extraFolders = current.effectiveExtraFolders
            let isAtRoot = current.navigation.isAtRoot
            targetReloadTasks[targetID]?.cancel()
            targetReloadTasks[targetID] = Task { [weak self, reader] in
                let result = await Self.readEntries(
                    reader: reader, item: item, folder: folder, extraFolders: extraFolders, isAtRoot: isAtRoot)
                guard !Task.isCancelled, let self,
                    self.isCurrent(sessionToken: sessionToken, targetID: targetID, targetToken: targetToken)
                else { return }
                self.targetReloadTasks.removeValue(forKey: targetID)
                guard let index = self.targetIndex(for: targetID) else { return }
                let latest = self.targets[index]
                guard latest.folder == folder, case .entries(let entries) = result else { return }
                var updated = self.buildTarget(
                    item: latest.item,
                    navigation: latest.navigation,
                    extraFolders: latest.extraFolders,
                    entries: entries,
                    style: latest.style,
                    slot: (latest.slotCentre, latest.slotHalfExtent),
                    platterRadius: self.platterRadius,
                    permissionDenied: false,
                    anchoredTo: latest.placement,
                    customSize: latest.customSize
                )
                let maxOffset = max(0, entries.count - updated.visibleCount)
                updated.offset = min(max(latest.offset, 0), maxOffset)
                self.targets[index] = updated
                self.pruneOrphanedState()
                if self.quickLookTargetID == targetID, let ql = self.quickLookEntry {
                    if let refreshed = entries.first(where: { $0.url == ql.url }) {
                        self.quickLookEntry = refreshed
                    } else {
                        self.closeQuickLook()
                    }
                }
                self.refreshClipboardStatus()
                self.onShow(Self.area(of: updated))
                if StackThumbnailPolicy.loadEnabled() {
                    self.loadThumbnails(for: updated, targetToken: targetToken, sessionToken: sessionToken)
                }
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
