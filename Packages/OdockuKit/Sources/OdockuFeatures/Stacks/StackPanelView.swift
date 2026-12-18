import SwiftUI

/// Picks the view for the open stack (fan or grid; the list is a menu).
struct StackPanelView: View {
    let target: StackController.Target
    let onOpen: (URL) -> Void
    let onOpenFolder: () -> Void
    let onOpenPrivacySettings: () -> Void

    var body: some View {
        if target.permissionDenied {
            StackPermissionView(
                target: target, onOpenPrivacySettings: onOpenPrivacySettings, onOpenFolder: onOpenFolder)
        } else {
            switch target.style {
            case .fan: StackFanView(target: target, onOpen: onOpen, onOpenFolder: onOpenFolder)
            case .grid: StackGridView(target: target, onOpen: onOpen, onOpenFolder: onOpenFolder)
            case .list: EmptyView()
            }
        }
    }
}
