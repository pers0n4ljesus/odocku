import AppKit
import Foundation
import OdockuCore

/// Callbacks for opening, browsing, previewing, dragging, dropping, and clipboard/context actions in an open stack.
@MainActor
struct StackActions {
    let onOpen: (URL) -> Void
    let onNavigate: (URL) -> Void
    let onGoBack: () -> Void
    let onGoForward: () -> Void
    let onJumpBreadcrumb: (URL) -> Void
    let onCreateFolder: (URL) -> Void
    let onCloseStack: () -> Void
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
