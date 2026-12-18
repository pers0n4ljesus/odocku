import OdockuCore
import SwiftUI

/// Settings › Ring (DESIGN.md › Settings › Ring). Read when the ring opens.
struct RingSettingsPane: View {
    @AppStorage(SettingsKey.iconSize) private var iconSize = RingGeometry.defaultSlot
    @AppStorage(SettingsKey.magnification) private var magnification = true
    @AppStorage(SettingsKey.magnificationAmount) private var magnificationAmount = RingMagnification.defaultAmount
    @AppStorage(SettingsKey.ringFullMode) private var fullMode: RingFullMode = .default

    @AppStorage(SettingsKey.showInnerRing) private var showInnerRing = true
    @AppStorage(SettingsKey.showDownloads) private var showDownloads = true
    @AppStorage(SettingsKey.showDocuments) private var showDocuments = true
    @AppStorage(SettingsKey.showApplicationsFolder) private var showApplications = true
    @AppStorage(SettingsKey.showRecentApps) private var showRecent = true
    @AppStorage(SettingsKey.recentAppsCount) private var recentCount = RingModel.Options().recentLimit
    @AppStorage(SettingsKey.stacksView) private var stacksView: StackViewStyle = .default
    @AppStorage(SettingsKey.stackFileThumbnails) private var stackFileThumbnails = false

    @AppStorage(SettingsKey.hubStatsStyle) private var statsStyle: HubStatsStyle = .default
    @AppStorage(SettingsKey.showHubNetworkSpeed) private var showNetworkSpeed = true

    @AppStorage(SettingsKey.runningDots) private var runningDots = true
    @AppStorage(SettingsKey.notificationBadges) private var notificationBadges = true

    private var showStats: Binding<Bool> {
        Binding(get: { statsStyle == .text }, set: { statsStyle = $0 ? .text : .off })
    }

    var body: some View {
        Form {
            Section("Layout") {
                LabeledContent("Icon size") {
                    Slider(value: $iconSize, in: RingGeometry.minSlot...RingGeometry.maxSlot, step: 1)
                        .frame(width: 180)
                }
                Toggle("Magnification", isOn: $magnification)
                if magnification {
                    LabeledContent("Amount") {
                        Slider(value: $magnificationAmount, in: RingMagnification.range)
                            .frame(width: 180)
                    }
                }
                LabeledContent {
                    Picker("When ring is full", selection: $fullMode) {
                        Text("Second ring").tag(RingFullMode.secondRing)
                        Text("Pages").tag(RingFullMode.pages)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                } label: {
                    Text("When ring is full")
                    Text("Second ring surrounds the first. Pages change with the scroll wheel.")
                }
            }
            Section {
                Toggle("Show inner ring", isOn: $showInnerRing)
                Toggle("Applications", isOn: $showApplications)
                Toggle("Downloads", isOn: $showDownloads)
                Toggle("Documents", isOn: $showDocuments)
                Toggle("Show recent apps", isOn: $showRecent)
                if showRecent {
                    LabeledContent("Recent apps") {
                        Picker("Recent apps", selection: $recentCount) {
                            ForEach(1...RingModel.Options.maxRecentCount, id: \.self) { Text("\($0)").tag($0) }
                        }
                        .labelsHidden()
                        .fixedSize()
                    }
                }
                LabeledContent("Stacks view as") {
                    Picker("Stacks view as", selection: $stacksView) {
                        Text("Fan").tag(StackViewStyle.fan)
                        Text("Grid").tag(StackViewStyle.grid)
                        Text("List").tag(StackViewStyle.list)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                }
                Toggle("Show file thumbnails in stacks", isOn: $stackFileThumbnails)
            } header: {
                Text("Contents")
            } footer: {
                Text("Drag icons to reorder, drag one off the ring to remove it, drop an app from Finder to add it.")
            }
            CustomFoldersSection()
            ExplorerShortcutsSection()
            Section("Hub") {
                Toggle(isOn: showStats) {
                    Text("Show CPU, GPU and RAM")
                    Text("Live percentages in the centre. Updates only while the ring is open.")
                }
                Toggle(isOn: $showNetworkSpeed) {
                    Text("Show network speed")
                    Text("Live download and upload throughput in the centre.")
                }
            }
            Section("Indicators") {
                Toggle("Running dots", isOn: $runningDots)
                Toggle("Notification badges", isOn: $notificationBadges)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Ring")
    }
}
