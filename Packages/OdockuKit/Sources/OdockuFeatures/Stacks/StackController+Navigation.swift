import Foundation
import OdockuCore
import OdockuSystem

/// In-place folder navigation (subfolders, Back/Forward history, parent, breadcrumb jump) for an open stack.
extension StackController {
    func navigateInto(_ folder: URL, in targetID: String) {
        guard var navigation = target(for: targetID)?.navigation, navigation.navigate(to: folder) else { return }
        loadNavigated(navigation: navigation, in: targetID)
    }

    func goBack(in targetID: String) {
        guard var navigation = target(for: targetID)?.navigation, navigation.goBack() != nil else { return }
        loadNavigated(navigation: navigation, in: targetID)
    }

    func goForward(in targetID: String) {
        guard var navigation = target(for: targetID)?.navigation, navigation.goForward() != nil else { return }
        loadNavigated(navigation: navigation, in: targetID)
    }

    func goUp(in targetID: String) {
        guard var navigation = target(for: targetID)?.navigation, navigation.goUp() != nil else { return }
        loadNavigated(navigation: navigation, in: targetID)
    }

    func jump(to folder: URL, in targetID: String) {
        guard var navigation = target(for: targetID)?.navigation, navigation.jump(to: folder) else { return }
        loadNavigated(navigation: navigation, in: targetID)
    }

    private func loadNavigated(navigation: FolderNavigation, in targetID: String) {
        guard let current = target(for: targetID) else { return }
        activeTargetID = targetID
        let sessionToken = sessionGeneration
        let targetToken = bumpGeneration(for: targetID)
        targetThumbnailTasks.removeValue(forKey: targetID)?.cancel()
        targetReloadTasks.removeValue(forKey: targetID)?.cancel()
        targetTasks.removeValue(forKey: targetID)?.cancel()
        if quickLookTargetID == targetID {
            closeQuickLook()
        }
        hoveredEntryURL = nil

        let item = current.item
        let folder = navigation.currentFolder
        let rootExtraFolders = current.extraFolders
        let readExtraFolders = navigation.isAtRoot ? rootExtraFolders : []
        let style = current.style
        let slot = (current.slotCentre, current.slotHalfExtent)
        let platterRadius = self.platterRadius

        targetTasks[targetID] = Task { [weak self, reader] in
            let promptTimer = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(S.tccPromptDismissDelay))
                guard !Task.isCancelled, let self,
                    self.isCurrent(sessionToken: sessionToken, targetID: targetID, targetToken: targetToken)
                else { return }
                self.onPermissionPrompt()
            }
            let status = await reader.probeAccess(of: folder)
            promptTimer.cancel()
            guard !Task.isCancelled, let self,
                self.isCurrent(sessionToken: sessionToken, targetID: targetID, targetToken: targetToken)
            else { return }

            let result: FolderReadResult
            if status == .denied {
                result = .permissionDenied
            } else {
                result = await Self.readEntries(
                    reader: reader, item: item, folder: folder, extraFolders: readExtraFolders,
                    isAtRoot: navigation.isAtRoot)
            }
            guard !Task.isCancelled,
                self.isCurrent(sessionToken: sessionToken, targetID: targetID, targetToken: targetToken)
            else { return }
            self.targetTasks.removeValue(forKey: targetID)
            guard let index = self.targetIndex(for: targetID) else { return }

            let latestPlacement = self.targets[index].placement
            let customSize = self.targets[index].customSize
            let entries: [StackEntry]
            let permissionDenied: Bool
            switch result {
            case .permissionDenied:
                entries = []
                permissionDenied = true
            case .entries(let read):
                entries = read
                permissionDenied = false
            }

            let updated = self.buildTarget(
                item: item,
                navigation: navigation,
                extraFolders: rootExtraFolders,
                entries: entries,
                style: style,
                slot: slot,
                platterRadius: platterRadius,
                permissionDenied: permissionDenied,
                anchoredTo: latestPlacement,
                customSize: customSize
            )
            self.refreshClipboardStatus()
            self.onShow(Self.area(of: updated))
            self.targets[index] = updated
            self.pruneOrphanedState()
            if !permissionDenied, StackThumbnailPolicy.loadEnabled() {
                self.loadThumbnails(for: updated, targetToken: targetToken, sessionToken: sessionToken)
            }
        }
    }
}
