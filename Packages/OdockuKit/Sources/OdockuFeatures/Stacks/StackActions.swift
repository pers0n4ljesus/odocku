import AppKit
import Foundation
import OdockuCore

/// Callbacks for opening, browsing, previewing, dragging, dropping, and clipboard/context actions in an open stack.
@MainActor
struct StackActions {
    let onActivate: () -> Void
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
    let onResizeStack: (CGSize) -> Void

    static let empty = StackActions(
        onActivate: {}, onOpen: { _ in }, onNavigate: { _ in }, onGoBack: {}, onGoForward: {},
        onJumpBreadcrumb: { _ in }, onCreateFolder: { _ in }, onCloseStack: {},
        onOpenFolder: {}, onOpenPrivacySettings: {}, onQuickLook: { _ in },
        onShowInFinder: { _ in }, onCopy: { _ in }, onPasteInto: { _, _ in },
        onDropInto: { _, _ in false }, onTrash: { _ in }, onHoverEntry: { _ in },
        onFileDragBegan: {}, onFileDragEnded: { _ in }, onResizeStack: { _ in })
}
