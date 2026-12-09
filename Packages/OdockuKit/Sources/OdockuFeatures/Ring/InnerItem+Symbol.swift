import OdockuCore

extension InnerItem {
    /// SF Symbol drawn on the item's glass circle.
    var symbolName: String {
        switch self {
        case .launchpad: "square.grid.2x2.fill"
        case .downloads: "arrow.down.circle.fill"
        case .documents: "folder.fill"
        case .minimisedWindows: "macwindow"
        case .applications: "app.dashed"
        case .settings: "gearshape.fill"
        }
    }
}
