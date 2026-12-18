import Foundation
import OdockuCore
import OdockuSystem

/// In-place folder navigation (subfolders, Back/Forward history, parent, breadcrumb jump) for an open stack.
extension StackController {
    func navigateInto(_ folder: URL) {
        guard var navigation = target?.navigation, navigation.navigate(to: folder) else { return }
        loadNavigated(navigation: navigation)
    }

    func goBack() {
        guard var navigation = target?.navigation, navigation.goBack() != nil else { return }
        loadNavigated(navigation: navigation)
    }

    func goForward() {
        guard var navigation = target?.navigation, navigation.goForward() != nil else { return }
        loadNavigated(navigation: navigation)
    }

    func goUp() {
        guard var navigation = target?.navigation, navigation.goUp() != nil else { return }
        loadNavigated(navigation: navigation)
    }

    func jump(to folder: URL) {
        guard var navigation = target?.navigation, navigation.jump(to: folder) else { return }
        loadNavigated(navigation: navigation)
    }

    private func loadNavigated(navigation: FolderNavigation) {
        guard let current = target else { return }
        generation &+= 1
        let token = generation
        thumbnailTask?.cancel()
        thumbnailTask = nil
        reloadTask?.cancel()
        closeQuickLook()
        hoveredEntryURL = nil
        thumbnails = [:]

        let item = current.item
        let folder = navigation.currentFolder
        let rootExtraFolders = current.extraFolders
        let readExtraFolders = navigation.isAtRoot ? rootExtraFolders : []
        let style = current.style
        let slot = (current.slotCentre, current.slotHalfExtent)
        let platterRadius = self.platterRadius

        reloadTask = Task { [weak self, reader] in
            let promptTimer = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(S.tccPromptDismissDelay))
                guard !Task.isCancelled, let self, self.generation == token else { return }
                self.onPermissionPrompt()
            }
            let status = await reader.probeAccess(of: folder)
            promptTimer.cancel()
            guard !Task.isCancelled, let self, self.generation == token else { return }

            let result: FolderReadResult
            if status == .denied {
                result = .permissionDenied
            } else {
                result = await Self.readEntries(
                    reader: reader, item: item, folder: folder, extraFolders: readExtraFolders,
                    isAtRoot: navigation.isAtRoot)
            }
            guard !Task.isCancelled, self.generation == token else { return }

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
                permissionDenied: permissionDenied
            )
            self.refreshClipboardStatus()
            self.onShow(Self.area(of: updated))
            self.target = updated
            if !permissionDenied, StackThumbnailPolicy.loadEnabled() {
                self.loadThumbnails(for: updated, token: token)
            }
        }
    }
}
