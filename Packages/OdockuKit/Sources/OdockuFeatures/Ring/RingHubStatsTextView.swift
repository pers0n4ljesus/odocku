import OdockuCore
import OdockuDesign
import SwiftUI

/// Minimal 2-zone circular complication for hub stats: 3-column CPU · GPU · RAM equator above
/// refined `↓`/`↑` network speeds, showing "–" while unreadable.
/// Never truncates: `ViewThatFits` picks the largest font size whose block fits the hub at its natural size.
struct RingHubStatsTextView: View {
    let gauges: HubGaugeModel
    let diameter: CGFloat

    @Environment(\.colorScheme) private var colorScheme
    private typealias G = GlassTokens.Gauge

    var body: some View {
        ViewThatFits {
            ForEach(fontSizes, id: \.self) { size in
                block(fontSize: size).fixedSize()
            }
        }
        .foregroundStyle(.primary)
        .shadow(
            color: colorScheme == .dark ? .black.opacity(G.textShadowOpacity) : .clear,
            radius: G.textShadowRadius,
            y: G.textShadowY
        )
        .frame(width: diameter * G.textWidthRatio, height: diameter * G.textHeightRatio)
        .frame(width: diameter, height: diameter)
        .accessibilityElement()
        .accessibilityLabel(gauges.textSummary)
    }

    /// Preferred size (scaled with the hub) first, then one point smaller at a time down to the floor.
    private var fontSizes: [CGFloat] {
        let ratio = gauges.showNetworkSpeed ? G.textFontRatio : G.textSoloFontRatio
        let ceiling = gauges.showNetworkSpeed ? G.textFontMax : G.textSoloFontMax
        let preferred = min(max(diameter * ratio, G.textFontMin), ceiling).rounded(.down)
        return Array(stride(from: preferred, through: min(preferred, G.textFontFloor), by: -1))
    }

    private func block(fontSize size: CGFloat) -> some View {
        let showSystem = gauges.style == .text
        let showNetwork = gauges.showNetworkSpeed
        let netSize = showSystem ? size * G.networkFontScale : size
        return VStack(spacing: G.sectionSpacing) {
            if showSystem {
                HStack(spacing: G.metricColumnSpacing) {
                    metricColumn(label: "CPU", value: gauges.cpu, size: size)
                    metricColumn(label: "GPU", value: gauges.gpu, size: size)
                    metricColumn(label: "RAM", value: gauges.memory, size: size)
                }
            }
            if showSystem && showNetwork {
                Capsule()
                    .fill(Color.primary.opacity(G.dividerOpacity))
                    .frame(width: diameter * G.dividerWidthRatio, height: G.dividerHeight)
            }
            if showNetwork {
                Grid(alignment: .leading, horizontalSpacing: G.networkColumnGap, verticalSpacing: G.networkRowSpacing) {
                    networkRow(
                        symbol: "arrow.down",
                        color: colorScheme == .dark ? G.downloadArrowColor : G.downloadArrowLightColor,
                        bytesPerSec: gauges.network?.downloadBytesPerSec,
                        size: netSize
                    )
                    networkRow(
                        symbol: "arrow.up",
                        color: colorScheme == .dark ? G.uploadArrowColor : G.uploadArrowLightColor,
                        bytesPerSec: gauges.network?.uploadBytesPerSec,
                        size: netSize
                    )
                }
            }
        }
    }

    private func metricColumn(label: String, value: Double?, size: CGFloat) -> some View {
        VStack(spacing: G.metricStackSpacing) {
            Text(value.map { "\(Int(($0 * 100).rounded()))%" } ?? "–")
                .font(.system(size: size, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(.primary)
            Text(label)
                .font(
                    .system(size: max(G.metricLabelMin, size * G.metricLabelRatio), weight: .medium, design: .rounded)
                )
                .tracking(G.metricLabelTracking)
                .foregroundStyle(.primary.opacity(G.textLabelOpacity))
        }
    }

    private func networkRow(symbol: String, color: Color, bytesPerSec: Double?, size: CGFloat) -> some View {
        GridRow {
            Image(systemName: symbol)
                .font(.system(size: size * G.networkArrowScale, weight: .semibold))
                .foregroundStyle(color)
            speedValue(bytesPerSec, size: size)
                .gridColumnAlignment(.trailing)
        }
    }

    @ViewBuilder
    private func speedValue(_ bytesPerSec: Double?, size: CGFloat) -> some View {
        if let bytesPerSec {
            let parts = NetworkSpeed.formatParts(bytesPerSec)
            HStack(alignment: .firstTextBaseline, spacing: G.networkUnitGap) {
                Text(parts.value)
                    .font(.system(size: size, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(.primary)
                Text(parts.unit)
                    .font(.system(size: size * G.networkUnitScale, weight: .medium, design: .rounded))
                    .foregroundStyle(.primary.opacity(G.unitOpacity))
            }
        } else {
            Text("–")
                .font(.system(size: size, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
        }
    }
}
