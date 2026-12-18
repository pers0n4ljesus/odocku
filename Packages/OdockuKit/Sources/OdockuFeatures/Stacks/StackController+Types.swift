import CoreGraphics
import Foundation
import OdockuCore

/// Value types carried by `StackController` for each open stack target and list menu request.
extension StackController {
    struct Target: Identifiable {
        var id: String { item.id }
        let item: InnerItem
        var navigation: FolderNavigation
        var folder: URL { navigation.currentFolder }
        var rootFolder: URL { navigation.rootFolder }
        let extraFolders: [URL]
        var effectiveExtraFolders: [URL] { navigation.isAtRoot ? extraFolders : [] }
        /// `.fan` or `.grid` (a list is a menu and never becomes a target).
        let style: StackViewStyle
        /// Every entry; a fan shows `visibleCount` of them starting at `offset` (the scroll wheel moves it).
        var entries: [StackEntry]
        var visibleCount: Int
        var offset = 0
        var customSize: CGSize?
        var placement: PreviewPanelLayout.Placement
        let slotCentre: CGPoint
        let slotHalfExtent: Double
        /// The clicked item's centre y; the fan's first icon lines up with it.
        var slotY: Double { slotCentre.y }
        let screenHeight: Double
        /// True when macOS denied Files & Folders access; renders a glass permission card instead of entries.
        var permissionDenied: Bool

        /// What a fan draws now; a grid scrolls itself and draws all.
        var visibleEntries: [StackEntry] {
            style == .fan ? Array(entries.dropFirst(offset).prefix(visibleCount)) : entries
        }
        var canScroll: Bool { !permissionDenied && style == .fan && entries.count > visibleCount }
    }

    /// A list stack is popped as a stock menu by the panel controller.
    struct ListRequest {
        let folder: URL
        let entries: [StackEntry]
        /// Overlay-local top corner of the menu, on the side with room.
        let point: CGPoint
        let permissionDenied: Bool
    }
}
