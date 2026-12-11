import OdockuCore
import SwiftUI

/// Settings › General › Ring: how the ring looks, with what each look costs, so people can trade looks for
/// memory. Peaks were measured on a 5K display (ARCHITECTURE › Performance); smaller displays use less.
struct RingAppearanceSection: View {
    @Binding var background: RingBackground
    @Binding var glassAnimation: GlassAnimation
    @Binding var dimDesktop: Bool

    var body: some View {
        Section {
            Picker("Background", selection: $background) {
                ForEach(RingBackground.allCases, id: \.self) { Text($0.displayName).tag($0) }
            }
            if background == .glass {
                Picker("Glass animation", selection: $glassAnimation) {
                    ForEach(GlassAnimation.allCases, id: \.self) { Text($0.displayName).tag($0) }
                }
            }
            Toggle("Dim the desktop", isOn: $dimDesktop)
        } header: {
            Text("Ring")
        } footer: {
            Text(costNote)
        }
    }

    private var costNote: String {
        switch background {
        case .glass where glassAnimation == .grow:
            "Growing glass briefly uses about 100 MB more memory each time the ring opens or closes."
        case .glass:
            "Liquid Glass briefly uses about 60 MB more memory while the ring opens."
        case .solid:
            "A solid background uses the least memory. Dimming costs nothing extra."
        case .none:
            "Just the icons and buttons. Stacks and hints keep a solid background so they stay readable."
        }
    }
}

extension RingBackground {
    var displayName: String {
        switch self {
        case .glass: "Liquid Glass"
        case .solid: "Solid"
        case .none: "None"
        }
    }
}

extension GlassAnimation {
    var displayName: String {
        switch self {
        case .fade: "Fade in"
        case .grow: "Grow from pointer"
        }
    }
}
