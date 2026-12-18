import CoreGraphics
import SwiftUI

/// Picks the view for the open stack (fan or grid; the list is a menu).
struct StackPanelView: View {
    let target: StackController.Target
    let thumbnails: [URL: CGImage]
    let selectedURL: URL?
    let onHoverEntry: (URL?) -> Void
    let onOpen: (URL) -> Void
    let onOpenFolder: () -> Void
    let onOpenPrivacySettings: () -> Void

    var body: some View {
        if target.permissionDenied {
            StackPermissionView(
                target: target, onOpenPrivacySettings: onOpenPrivacySettings, onOpenFolder: onOpenFolder)
        } else {
            switch target.style {
            case .fan:
                StackFanView(
                    target: target, thumbnails: thumbnails, selectedURL: selectedURL, onHoverEntry: onHoverEntry,
                    onOpen: onOpen, onOpenFolder: onOpenFolder)
            case .grid:
                StackGridView(
                    target: target, thumbnails: thumbnails, selectedURL: selectedURL, onHoverEntry: onHoverEntry,
                    onOpen: onOpen, onOpenFolder: onOpenFolder)
            case .list: EmptyView()
            }
        }
    }
}
