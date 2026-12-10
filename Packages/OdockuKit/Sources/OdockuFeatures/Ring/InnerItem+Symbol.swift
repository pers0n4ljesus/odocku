import OdockuCore

extension InnerItem {
    /// SF Symbol drawn on the item's glass circle.
    var symbolName: String {
        switch self {
        case .applications: "square.grid.2x2.fill"
        case .downloads: "arrow.down.circle.fill"
        case .documents: "folder.fill"
        case .minimisedWindows: "macwindow"
        case .settings: "gearshape.fill"
        }
    }
}
