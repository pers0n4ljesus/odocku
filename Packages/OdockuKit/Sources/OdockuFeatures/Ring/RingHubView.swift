import OdockuCore
import OdockuDesign
import SwiftUI

/// Centre hub: the hovered item's name + subtitle; the stats (fluid gauges or percentages, per `HubStatsStyle`) otherwise. No search (Spotlight does it), no hide-Dock
/// toggle (menu bar + Settings have it), Settings lives on the inner ring — user decisions 2026-12-09.
/// Its glass disc is part of `RingGlassShape`; this view only draws the content on top.
struct RingHubView: View {
    let title: String?
    let subtitle: String?
    let geometry: RingGeometry
    let gauges: HubGaugeModel

    private typealias R = GlassTokens.Ring
    private var scale: CGFloat { geometry.slotSize / RingGeometry.referenceSlot }

    private var showStats: Bool { gauges.style != .off && title == nil }

    var body: some View {
        ZStack {
            // Stats sit behind the name and fade (never scale) while an item is hovered.
            Group {
                switch gauges.style {
                case .fluid: RingHubGaugeView(gauges: gauges, diameter: geometry.hubDiameter, isActive: showStats)
                case .text: RingHubStatsTextView(gauges: gauges, diameter: geometry.hubDiameter)
                case .off: EmptyView()
                }
            }
            .opacity(showStats ? 1 : 0)
            .animation(.easeInOut(duration: GlassTokens.Gauge.fadeDuration), value: showStats)
            .allowsHitTesting(false)
            text
        }
        .frame(width: geometry.hubDiameter, height: geometry.hubDiameter)
    }

    private var text: some View {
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
    }
}
