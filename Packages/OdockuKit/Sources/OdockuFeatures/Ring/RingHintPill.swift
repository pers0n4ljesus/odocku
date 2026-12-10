import OdockuDesign
import SwiftUI

/// Bottom-of-screen key hints: key-cap chips followed by what they do. One native glass capsule with
/// plain-fill chips on it. "Hover → windows" joins the list when window previews land (M4).
struct RingHintPill: View {
    static let hints: [(key: String, action: String)] = [("Click", "open"), ("esc", "close")]

    private typealias H = GlassTokens.Hint
    private typealias R = GlassTokens.Ring

    var body: some View {
        HStack(spacing: H.groupSpacing) {
            ForEach(Self.hints, id: \.key) { hint in
                HStack(spacing: H.keyToLabel) {
                    Text(hint.key)
                        .font(.callout.weight(.semibold))
                        .padding(.horizontal, H.keyPaddingH)
                        .padding(.vertical, H.keyPaddingV)
                        .background(RoundedRectangle(cornerRadius: H.keyCorner).fill(.white.opacity(R.chipFill)))
                    Text(hint.action).font(.callout)
                }
            }
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, H.horizontalPadding)
        .frame(height: H.height)
        .ringSurface(.clear, in: .capsule)
        .allowsHitTesting(false)  // clicks fall through to the scrim, which closes the ring
        .accessibilityElement(children: .combine)
    }
}
