import OdockuDesign
import SwiftUI

/// Plain-text hub stats: CPU / GPU / RAM as percentages, "–" when unreadable.
/// Never truncates: `ViewThatFits` picks the largest font size whose block fits the hub at its natural size.
struct RingHubStatsTextView: View {
    let gauges: HubGaugeModel
    let diameter: CGFloat

    private typealias G = GlassTokens.Gauge

    var body: some View {
        ViewThatFits {
            ForEach(fontSizes, id: \.self) { size in
                block.font(.system(size: size, design: .rounded)).fixedSize()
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

    private var block: some View {
        Grid(alignment: .leading, horizontalSpacing: G.textColumnGap, verticalSpacing: G.textRowSpacing) {
            row("CPU", gauges.cpu)
            row("GPU", gauges.gpu)
            row("RAM", gauges.memory)
        }
    }

    private func row(_ label: String, _ value: Double?) -> some View {
        GridRow {
            Text(label).fontWeight(.semibold).opacity(G.textLabelOpacity)
            Text(value.map { "\(Int(($0 * 100).rounded()))%" } ?? "–")
                .fontWeight(.heavy)
                .monospacedDigit()
                .gridColumnAlignment(.trailing)
        }
    }
}
