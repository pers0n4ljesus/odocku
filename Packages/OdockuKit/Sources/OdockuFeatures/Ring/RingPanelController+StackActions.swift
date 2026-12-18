import AppKit
import OdockuCore
import OdockuSystem

/// File-transfer, clipboard, trash, and folder-creation actions for open stacks and folder slots.
extension RingPanelController {
    func finishStackFileDrag(_ operation: NSDragOperation) {
        dim.ignoresMouseEvents = false
        guard isOpen, !operation.isEmpty else { return }
        if operation.contains(.move) || operation.contains(.delete) {
            stacks.reloadAll()
            refreshBinCount()
        }
    }

    func handleFolderDrop(_ urls: [URL], to destination: URL) -> Bool {
        let fileURLs = urls.filter(\.isFileURL)
        guard !fileURLs.isEmpty else { return false }
        let optionPressed = NSEvent.modifierFlags.contains(.option)
        let previewOp: FileTransferOperation = optionPressed ? .copy : .move
        guard
            fileURLs.contains(where: {
                FileTransferPlan.canTransfer(source: $0, into: destination, operation: previewOp)
            })
        else { return false }
        Task { [weak self, fileTransfer] in
            let outcome = await fileTransfer.transfer(
                fileURLs, to: destination, explicitOperation: nil, optionPressed: optionPressed)
            guard let self else { return }
            if outcome.succeeded > 0, self.isOpen {
                self.stacks.reloadAll()
                self.refreshBinCount()
            }
            if outcome.failed > 0 {
                NSSound.beep()
            }
        }
        return true
    }

    func copyStackEntry(_ url: URL) {
        FileClipboard.copy([url])
        stacks.refreshClipboardStatus()
    }

    func pasteClipboard(into destination: URL, operation: FileTransferOperation) {
        let urls = FileClipboard.fileURLs()
        guard !urls.isEmpty else {
            NSSound.beep()
            return
        }
        Task { [weak self, fileTransfer] in
            let outcome = await fileTransfer.transfer(
                urls, to: destination, explicitOperation: operation, optionPressed: false)
            guard let self else { return }
            if outcome.succeeded > 0, self.isOpen {
                self.stacks.reloadAll()
                self.refreshBinCount()
            }
            if outcome.failed > 0 {
                NSSound.beep()
            }
        }
    }

    func trashStackEntry(_ url: URL) {
        Task { [weak self, fileTransfer] in
            let outcome = await fileTransfer.moveToTrash([url])
            guard let self else { return }
            if outcome.succeeded > 0, self.isOpen {
                self.stacks.reloadAll()
                self.refreshBinCount()
            }
            if outcome.failed > 0 {
                NSSound.beep()
            }
        }
    }

    func createNewFolder(in parent: URL) {
        Task { [weak self, fileTransfer] in
            let created = await fileTransfer.createFolder(named: "untitled folder", in: parent)
            guard let self else { return }
            if created != nil {
                if self.isOpen { self.stacks.reloadAll() }
            } else {
                NSSound.beep()
            }
        }
    }
}
