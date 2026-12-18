import Foundation
import OdockuCore
import SwiftUI

/// Context menu items shared by fan and grid stack entries and folder backgrounds.
@MainActor
enum StackContextMenu {
    @ViewBuilder
    static func entryItems(
        for entry: StackEntry, actions: StackActions, hasClipboardFiles: Bool
    ) -> some View {
        if entry.isDirectory {
            Button("Open Folder") { actions.onNavigate(entry.url) }
            Button("Open in Finder") { actions.onOpen(entry.url) }
        } else {
            Button("Open") { actions.onOpen(entry.url) }
        }
        Button("Quick Look") { actions.onQuickLook(entry) }
        Button("Show in Finder") { actions.onShowInFinder(entry.url) }
        Divider()
        Button("Copy") { actions.onCopy(entry.url) }
        if entry.isDirectory, hasClipboardFiles {
            Button("Paste Items") { actions.onPasteInto(entry.url, .copy) }
            Button("Move Items Here") { actions.onPasteInto(entry.url, .move) }
        }
        Divider()
        Button("Move to Bin") { actions.onTrash(entry.url) }
    }

    @ViewBuilder
    static func folderItems(
        for folder: URL, actions: StackActions, hasClipboardFiles: Bool
    ) -> some View {
        Button("New Folder") { actions.onCreateFolder(folder) }
        Button("Open in Finder") { actions.onOpenFolder() }
        if hasClipboardFiles {
            Divider()
            Button("Paste Items") { actions.onPasteInto(folder, .copy) }
            Button("Move Items Here") { actions.onPasteInto(folder, .move) }
        }
    }
}
