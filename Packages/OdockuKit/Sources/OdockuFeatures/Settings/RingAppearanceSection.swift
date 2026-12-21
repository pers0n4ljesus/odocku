import OdockuCore
import OdockuDesign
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
            if background == .glass && GlassTokens.supportsLiquidGlass {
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
        case .glass where !GlassTokens.supportsLiquidGlass:
            "Translucent glass adapts to your wallpaper and Light or Dark Mode."
        case .glass where glassAnimation == .grow:
            "Growing glass briefly uses about 100 MB more memory each time the ring opens or closes."
        case .glass:
            "Liquid Glass briefly uses about 60 MB more memory while the ring opens."
        case .solid:
            "A solid background uses the least memory. Dimming costs nothing extra."
        }
    }
}

extension RingBackground {
    var displayName: String {
        switch self {
        case .glass: GlassTokens.supportsLiquidGlass ? "Liquid Glass" : "Translucent"
        case .solid: "Solid"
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
