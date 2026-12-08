import OdockuCore

extension HotCorner {
    var displayName: String {
        switch self {
        case .none: "None"
        case .topLeft: "Top left"
        case .topRight: "Top right"
        case .bottomLeft: "Bottom left"
        case .bottomRight: "Bottom right"
        }
    }
}
