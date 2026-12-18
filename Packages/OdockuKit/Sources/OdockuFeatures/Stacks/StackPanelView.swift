import CoreGraphics
import SwiftUI

/// Picks the view for the open stack (fan or grid; the list is a menu).
struct StackPanelView: View {
    let target: StackController.Target
    let thumbnails: [URL: CGImage]
    let selectedURL: URL?
    let hasClipboardFiles: Bool
    let stackIconSize: Double
    let actions: StackActions

    var body: some View {
        if target.permissionDenied {
            StackPermissionView(
                target: target,
                onActivate: actions.onActivate,
                onOpenPrivacySettings: actions.onOpenPrivacySettings,
                onOpenFolder: actions.onOpenFolder,
                onGoBack: actions.onGoBack
            )
        } else {
            switch target.style {
            case .fan:
                StackFanView(
                    target: target, thumbnails: thumbnails, selectedURL: selectedURL,
                    hasClipboardFiles: hasClipboardFiles, actions: actions)
            case .grid:
                StackGridView(
                    target: target, thumbnails: thumbnails, selectedURL: selectedURL,
                    hasClipboardFiles: hasClipboardFiles, stackIconSize: stackIconSize, actions: actions)
            case .list: EmptyView()
            }
        }
    }
}
