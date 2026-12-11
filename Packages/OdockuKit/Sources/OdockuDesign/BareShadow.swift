import SwiftUI

/// A soft shadow that keeps icons and text legible on any wallpaper when the ring has no platter
/// (Ring background › None). Absent otherwise, so other looks pay nothing for it.
private struct BareShadow: ViewModifier {
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            content.shadow(color: GlassTokens.Color.bareShadow, radius: GlassTokens.Ring.bareShadowRadius)
        } else {
            content
        }
    }
}

extension View {
    public func bareShadow(_ enabled: Bool) -> some View {
        modifier(BareShadow(enabled: enabled))
    }
}
