import AppKit
import OdockuCore
import OdockuSystem
import SwiftUI

/// Settings › Window Previews (DESIGN.md › Settings › Window Previews). Read when the ring opens.
struct WindowPreviewsSettingsPane: View {
    @AppStorage(SettingsKey.showWindowPreviews) private var showPreviews = true
    @AppStorage(SettingsKey.previewHoverDelay) private var hoverDelay = 0.0
    @AppStorage(SettingsKey.thumbnailSize) private var thumbnailSize = ThumbnailSize.defaultWidth

    @AppStorage(SettingsKey.includeMinimisedWindows) private var includeMinimised = true
    @AppStorage(SettingsKey.includeOtherSpaces) private var includeOtherSpaces = true
    @AppStorage(SettingsKey.includeHiddenApps) private var includeHiddenApps = true

    @AppStorage(SettingsKey.clickAppWithWindows) private var clickAction: AppClickAction = .default
    @AppStorage(SettingsKey.closeFromPreview) private var closeFromPreview = true

    private let permissions = AppCoordinator.shared.permissions

    var body: some View {
        Form {
            Section("Thumbnails") {
                Toggle("Show window previews on hover", isOn: $showPreviews)
                if showPreviews {
                    LabeledContent("Hover delay") {
                        Slider(value: $hoverDelay, in: 0...1, step: 0.05)
                            .frame(width: 180)
                    }
                    LabeledContent("Thumbnail size") {
                        Slider(value: $thumbnailSize, in: ThumbnailSize.range, step: 10)
                            .frame(width: 180)
                    }
                }
            }
            Section("Which windows") {
                Toggle("Include minimised windows", isOn: $includeMinimised)
                Toggle("Include windows on other Spaces", isOn: $includeOtherSpaces)
                Toggle("Include windows of hidden apps", isOn: $includeHiddenApps)
            }
            Section("Actions") {
                LabeledContent("Clicking an app with windows") {
                    Picker("Clicking an app with windows", selection: $clickAction) {
                        Text("Bring all forward").tag(AppClickAction.bringAllForward)
                        Text("Cycle windows").tag(AppClickAction.cycle)
                    }
                    .labelsHidden()
                    .fixedSize()
                }
                Toggle("Close windows from preview", isOn: $closeFromPreview)
            }
            Section {
                LabeledContent("Screen Recording") {
                    if permissions.screenRecordingGranted {
                        Label("Granted", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.secondary)
                    } else {
                        HStack {
                            Text("Not granted").foregroundStyle(.secondary)
                            Button("Open System Settings…") { permissions.openSettings(for: .screenRecording) }
                        }
                    }
                }
            } header: {
                Text("Permission")
            } footer: {
                Text("Thumbnails need Screen Recording. Without it, app icons stand in.")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Window Previews")
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            permissions.refresh()
        }
    }
}
