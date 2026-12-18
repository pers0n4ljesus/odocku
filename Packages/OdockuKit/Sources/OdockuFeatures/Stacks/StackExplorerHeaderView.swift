import Foundation
import OdockuCore
import OdockuDesign
import SwiftUI

/// Mini explorer header for grid stacks: Back/Forward buttons, clickable breadcrumb trail with drop support,
/// and New Folder / Open in Finder / Close buttons.
struct StackExplorerHeaderView: View {
    let navigation: FolderNavigation
    let actions: StackActions

    @State private var dropTargetedURL: URL?
    private typealias S = GlassTokens.Stack

    var body: some View {
        HStack(spacing: S.gridHeaderSpacing) {
            HStack(spacing: 0) {
                headerButton(
                    systemName: "chevron.left",
                    help: "Back (\(StackExplorerShortcuts.load(.back).displayString))",
                    label: "Back",
                    isEnabled: navigation.canGoBack,
                    action: actions.onGoBack
                )
                headerButton(
                    systemName: "chevron.right",
                    help: "Forward (\(StackExplorerShortcuts.load(.forward).displayString))",
                    label: "Forward",
                    isEnabled: navigation.canGoForward,
                    action: actions.onGoForward
                )
            }

            breadcrumbTrail

            HStack(spacing: S.headerButtonGroupSpacing) {
                headerButton(
                    systemName: "folder.badge.plus",
                    help: "New Folder (⇧⌘N)",
                    label: "New Folder",
                    isEnabled: true,
                    isSecondary: true,
                    action: { actions.onCreateFolder(navigation.currentFolder) }
                )
                headerButton(
                    systemName: "arrow.up.forward.square",
                    help: "Open in Finder",
                    label: "Open in Finder",
                    isEnabled: true,
                    isSecondary: true,
                    action: actions.onOpenFolder
                )
                headerButton(
                    systemName: "xmark",
                    help: "Close",
                    label: "Close",
                    isEnabled: true,
                    isSecondary: true,
                    action: actions.onCloseStack
                )
            }
        }
        .frame(height: S.gridHeaderHeight)
    }

    private var breadcrumbTrail: some View {
        let crumbs = navigation.breadcrumbs
        return ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: S.gridHeaderSpacing) {
                    ForEach(Array(crumbs.enumerated()), id: \.element.id) { index, crumb in
                        if index > 0 {
                            Image(systemName: "chevron.right")
                                .font(.system(size: S.breadcrumbIconSize, weight: .semibold))
                                .foregroundStyle(.tertiary)
                                .accessibilityHidden(true)
                        }
                        breadcrumbButton(crumb, isLast: index == crumbs.count - 1)
                            .id(crumb.id)
                    }
                }
                .padding(.horizontal, S.headerButtonGroupSpacing)
            }
            .onChange(of: navigation.currentFolder) { _, folder in
                proxy.scrollTo(folder, anchor: .trailing)
            }
        }
    }

    private func breadcrumbButton(_ crumb: FolderBreadcrumb, isLast: Bool) -> some View {
        let isDropTargeted = dropTargetedURL == crumb.url
        return Button {
            actions.onJumpBreadcrumb(crumb.url)
        } label: {
            Text(crumb.name)
                .font(.caption.weight(isLast ? .semibold : .regular))
                .foregroundStyle(isLast || isDropTargeted ? .primary : .secondary)
                .lineLimit(1)
                .padding(.horizontal, S.breadcrumbPaddingH)
                .padding(.vertical, S.breadcrumbPaddingV)
                .background {
                    if isDropTargeted {
                        RoundedRectangle(cornerRadius: S.breadcrumbCorner, style: .continuous)
                            .fill(Color.accentColor.opacity(S.selectionFillOpacity))
                            .overlay {
                                RoundedRectangle(cornerRadius: S.breadcrumbCorner, style: .continuous)
                                    .strokeBorder(Color.accentColor, lineWidth: S.dropStrokeWidth)
                            }
                    }
                }
        }
        .buttonStyle(.plain)
        .help(crumb.name)
        .dropDestination(for: URL.self) { urls, _ in
            actions.onDropInto(urls, crumb.url)
        } isTargeted: { targeted in
            if targeted {
                dropTargetedURL = crumb.url
            } else if dropTargetedURL == crumb.url {
                dropTargetedURL = nil
            }
        }
    }

    private func headerButton(
        systemName: String,
        help: String,
        label: String,
        isEnabled: Bool,
        isSecondary: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.caption.weight(isSecondary ? .regular : .semibold))
                .foregroundStyle(isEnabled ? (isSecondary ? .secondary : .primary) : .tertiary)
                .frame(width: S.headerButtonSize, height: S.headerButtonSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .help(help)
        .accessibilityLabel(label)
    }
}
