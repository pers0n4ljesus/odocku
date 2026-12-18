import Foundation
import OdockuCore
import OdockuDesign
import SwiftUI

/// Glass card shown beside the ring when macOS denies Files & Folders access for a stack.
struct StackPermissionView: View {
    let target: StackController.Target
    let onActivate: () -> Void
    let onOpenPrivacySettings: () -> Void
    let onOpenFolder: () -> Void
    let onGoBack: () -> Void

    @State private var shown = RingMotion.reduceMotion
    private typealias S = GlassTokens.Stack

    private var folderName: String {
        let display = FileManager.default.displayName(atPath: target.folder.path)
        return display.isEmpty ? target.item.displayName : display
    }

    var body: some View {
        let p = target.placement
        let slide = (p.side == .trailing ? -1 : 1) * S.slideDistance
        VStack(spacing: S.permissionCardSpacing) {
            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: S.permissionIconSize))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            VStack(spacing: 4) {
                Text("Allow access to \(folderName)")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Text("Grant Files and Folders access in System Settings to browse this folder from the ring.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: S.emptySpacing) {
                Button("Open Privacy & Security…", action: onOpenPrivacySettings)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                HStack(spacing: S.gridPadding) {
                    if !target.navigation.isAtRoot, target.navigation.canGoBack {
                        Button("Back", action: onGoBack)
                            .buttonStyle(.plain)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Button("Open in Finder", action: onOpenFolder)
                        .buttonStyle(.plain)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(S.permissionCardPadding)
        .frame(width: p.width, height: p.height)
        .ringSurface(.regular, in: RoundedRectangle(cornerRadius: S.gridCorner, style: .continuous))
        .contentShape(Rectangle())
        .onHover { inside in
            if inside { onActivate() }
        }
        .onTapGesture { onActivate() }  // taps on the card activate this stack and don't dismiss
        .position(x: p.x + p.width / 2 + (shown ? 0 : slide), y: p.y + p.height / 2)
        .animation(S.spring, value: shown)
        .onAppear { shown = true }
    }
}
