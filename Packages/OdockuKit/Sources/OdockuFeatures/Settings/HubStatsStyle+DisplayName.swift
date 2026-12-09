import OdockuCore

extension HubStatsStyle {
    var displayName: String {
        switch self {
        case .fluid: "Fluid"
        case .text: "Percentages"
        case .off: "Off"
        }
    }
}
