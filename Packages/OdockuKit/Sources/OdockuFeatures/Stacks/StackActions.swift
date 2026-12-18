import AppKit
import Foundation
import OdockuCore

/// Callbacks for opening, previewing, dragging, dropping, and clipboard/context actions in an open stack.
@MainActor
struct StackActions {
    let onOpen: (URL) -> Void
    let onOpenFolder: () -> Void
    let onOpenPrivacySettings: () -> Void
    let onQuickLook: (StackEntry) -> Void
    let onShowInFinder: (URL) -> Void
    let onCopy: (URL) -> Void
    let onPasteInto: (URL, FileTransferOperation) -> Void
    let onDropInto: ([URL], URL) -> Bool
    let onTrash: (URL) -> Void
    let onHoverEntry: (URL?) -> Void
    let onFileDragBegan: () -> Void
    let onFileDragEnded: (NSDragOperation) -> Void
}
