import SwiftUI

/// Settings window shell (design: wire-05-settings-all-panels.png).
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
    /// Reports the selected pane's name; the AppKit-hosted window doesn't bridge `navigationTitle` into its title.
    private let onPaneChange: (String) -> Void

    public init(onPaneChange: @escaping (String) -> Void = { _ in }) {
        self.onPaneChange = onPaneChange
    }

    public var body: some View {
        NavigationSplitView {
            List(Pane.allCases, selection: $selection) { pane in
                Label(pane.rawValue, systemImage: pane.symbol)
            }
            .frame(minWidth: 200) // the hosted split view ignores navigationSplitViewColumnWidth
            .toolbar(removing: .sidebarToggle) // System Settings has none; it sat on its own row under the traffic lights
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
            case .about:
                AboutSettingsPane()
            }
        }
        .onChange(of: selection, initial: true) { _, pane in onPaneChange(pane.rawValue) }
        .frame(minWidth: 680, minHeight: 460)
    }
}
