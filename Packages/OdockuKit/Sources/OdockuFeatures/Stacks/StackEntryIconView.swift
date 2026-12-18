import CoreGraphics
import Foundation
import OdockuDesign
import OdockuSystem
import SwiftUI

/// Renders a stack entry's Quick Look thumbnail when available, falling back to its cached file icon.
struct StackEntryIconView: View {
    let url: URL
    let thumbnail: CGImage?

    private typealias S = GlassTokens.Stack

    var body: some View {
        if let thumbnail {
            Image(decorative: thumbnail, scale: 1)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: S.thumbnailCorner, style: .continuous))
                .shadow(
                    color: .black.opacity(S.thumbnailShadowOpacity),
                    radius: S.thumbnailShadowRadius,
                    y: S.thumbnailShadowY
                )
                .frame(width: S.iconSize, height: S.iconSize)
        } else {
            Image(nsImage: IconCache.shared.icon(forFileAt: url, pointSize: S.iconSize))
                .resizable()
                .frame(width: S.iconSize, height: S.iconSize)
        }
    }
}
