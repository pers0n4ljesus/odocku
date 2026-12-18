import OdockuCore

extension InnerItem {
    /// SF Symbol drawn on the item's glass circle.
    var symbolName: String {
        switch self {
        case .applications: "square.grid.2x2.fill"
        case .downloads: "arrow.down.circle.fill"
        case .documents: "folder.fill"
        case .custom(let folder): folder.symbolName
        case .settings: "gearshape.fill"
        }
    }

    /// Tint colour for custom folders; built-ins use the default monochrome chip.
    var folderTint: FolderTint {
        if case .custom(let folder) = self { return folder.tint }
        return .none
    }
}
