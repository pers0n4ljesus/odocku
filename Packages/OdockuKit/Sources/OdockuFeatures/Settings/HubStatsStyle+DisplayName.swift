import OdockuCore

extension HubStatsStyle {
    var displayName: String {
        switch self {
        case .text: "Percentages"
        case .off: "Off"
        }
    }
}
