import OdockuCore
import OdockuDesign
import SwiftUI

/// Centre hub: the hovered item's name + subtitle; empty otherwise. No search (Spotlight does it), no hide-Dock
/// toggle (menu bar + Settings have it), Settings lives on the inner ring — user decisions 2026-12-09.
/// Its glass disc is part of `RingGlassShape`; this view only draws the content on top.
struct RingHubView: View {
    let title: String?
    let subtitle: String?
    let geometry: RingGeometry

    private typealias R = GlassTokens.Ring
    private var scale: CGFloat { geometry.slotSize / RingGeometry.referenceSlot }

    var body: some View {
        VStack(spacing: R.hubSpacing * scale) {
            if let title {
                Text(title).font(.caption.weight(.semibold)).foregroundStyle(.primary)
                    .lineLimit(2).multilineTextAlignment(.center)
                if let subtitle {
                    Text(subtitle).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .padding(R.hubSpacing * 3 * scale)
        .frame(width: geometry.hubDiameter, height: geometry.hubDiameter)
    }

}
