import OdockuCore
import OdockuDesign
import SwiftUI

/// Plain-text hub stats: CPU / GPU / RAM percentages and live download/upload throughput, "–" when unreadable.
/// Never truncates: `ViewThatFits` picks the largest font size whose block fits the hub at its natural size.
struct RingHubStatsTextView: View {
    let gauges: HubGaugeModel
    let diameter: CGFloat

    private typealias G = GlassTokens.Gauge

    var body: some View {
        ViewThatFits {
            ForEach(fontSizes, id: \.self) { size in
                block(fontSize: size).fixedSize()
            }
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(G.textShadowOpacity), radius: G.textShadowRadius)
        .frame(width: diameter * G.textWidthRatio, height: diameter * G.textHeightRatio)
        .frame(width: diameter, height: diameter)
        .accessibilityElement()
        .accessibilityLabel(gauges.textSummary)
    }

    /// Preferred size (scaled with the hub) first, then one point smaller at a time down to the floor.
    private var fontSizes: [CGFloat] {
        let preferred = min(max(diameter * G.textFontRatio, G.textFontMin), G.textFontMax).rounded(.down)
        return Array(stride(from: preferred, through: min(preferred, G.textFontFloor), by: -1))
    }

    private func block(fontSize size: CGFloat) -> some View {
        let showSystem = gauges.style == .text
        let showNetwork = gauges.showNetworkSpeed
        let networkSize = showSystem ? size * G.networkFontScale : size
        return VStack(spacing: G.sectionSpacing) {
            if showSystem {
                Grid(alignment: .leading, horizontalSpacing: G.textColumnGap, verticalSpacing: G.textRowSpacing) {
                    statRow("CPU", gauges.cpu)
                    statRow("GPU", gauges.gpu)
                    statRow("RAM", gauges.memory)
                }
                .font(.system(size: size, design: .rounded))
            }
            if showSystem && showNetwork {
                Rectangle()
                    .fill(.white.opacity(G.dividerOpacity))
                    .frame(width: diameter * 0.46, height: G.dividerHeight)
            }
            if showNetwork {
                Grid(alignment: .leading, horizontalSpacing: G.textColumnGap, verticalSpacing: G.textRowSpacing) {
                    networkRow("↓", gauges.network.map { NetworkSpeed.format($0.downloadBytesPerSec) })
                    networkRow("↑", gauges.network.map { NetworkSpeed.format($0.uploadBytesPerSec) })
                }
                .font(.system(size: networkSize, design: .rounded))
            }
        }
    }

    private func statRow(_ label: String, _ value: Double?) -> some View {
        GridRow {
            Text(label).fontWeight(.semibold).opacity(G.textLabelOpacity)
            Text(value.map { "\(Int(($0 * 100).rounded()))%" } ?? "–")
                .fontWeight(.heavy)
                .monospacedDigit()
                .gridColumnAlignment(.trailing)
        }
    }

    private func networkRow(_ symbol: String, _ value: String?) -> some View {
        GridRow {
            Text(symbol).fontWeight(.semibold).opacity(G.textLabelOpacity)
            Text(value ?? "–")
                .fontWeight(.heavy)
                .monospacedDigit()
                .gridColumnAlignment(.trailing)
        }
    }
}
