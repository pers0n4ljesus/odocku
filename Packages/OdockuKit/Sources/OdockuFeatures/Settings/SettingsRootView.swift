import SwiftUI

/// Settings window shell (design: wire-05-settings-all-panels.png). Panes land in M6.
public struct SettingsRootView: View {
    enum Pane: String, CaseIterable, Identifiable {
        case general = "General"
        case activation = "Activation"
        case ring = "Ring"
        case windowPreviews = "Window Previews"
        case nativeDock = "Native Dock"
        case about = "About"
        var id: Self { self }
        var symbol: String {
            switch self {
            case .general: "gearshape"
            case .activation: "keyboard"
            case .ring: "circle.circle"
            case .windowPreviews: "macwindow.on.rectangle"
            case .nativeDock: "dock.rectangle"
            case .about: "info.circle"
            }
        }
    }

    @State private var selection: Pane = .general

    public init() {}

    public var body: some View {
        NavigationSplitView {
            List(Pane.allCases, selection: $selection) { pane in
                Label(pane.rawValue, systemImage: pane.symbol)
            }
            .navigationSplitViewColumnWidth(200)
        } detail: {
            switch selection {
            case .general:
                GeneralSettingsPane()
            case .activation:
                ActivationSettingsPane()
            case .ring:
                RingSettingsPane()
            case .windowPreviews:
                WindowPreviewsSettingsPane()
            case .nativeDock:
                NativeDockSettingsPane()
            default:
                ContentUnavailableView(selection.rawValue, systemImage: selection.symbol, description: Text("Coming in M6"))
                    .navigationTitle(selection.rawValue)
            }
        }
        .frame(minWidth: 680, minHeight: 460)
    }
}
