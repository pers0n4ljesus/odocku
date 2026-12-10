import OdockuCore
import SwiftUI

/// Settings › Ring (DESIGN.md › Settings › Ring). Read when the ring opens.
struct RingSettingsPane: View {
    @AppStorage(SettingsKey.iconSize) private var iconSize = RingGeometry.defaultSlot
    @AppStorage(SettingsKey.magnification) private var magnification = true
    @AppStorage(SettingsKey.magnificationAmount) private var magnificationAmount = RingMagnification.defaultAmount
    @AppStorage(SettingsKey.ringFullMode) private var fullMode: RingFullMode = .default

    @AppStorage(SettingsKey.showInnerRing) private var showInnerRing = true
    @AppStorage(SettingsKey.showLaunchpad) private var showLaunchpad = true
    @AppStorage(SettingsKey.showDownloads) private var showDownloads = true
    @AppStorage(SettingsKey.showDocuments) private var showDocuments = true
    @AppStorage(SettingsKey.showMinimisedWindows) private var showMinimised = true
    @AppStorage(SettingsKey.showApplicationsFolder) private var showApplications = false
    @AppStorage(SettingsKey.showRecentApps) private var showRecent = true
    @AppStorage(SettingsKey.recentAppsCount) private var recentCount = RingModel.Options().recentLimit
    @AppStorage(SettingsKey.stacksView) private var stacksView: StackViewStyle = .default

    @AppStorage(SettingsKey.hubStatsStyle) private var statsStyle: HubStatsStyle = .default

    @AppStorage(SettingsKey.runningDots) private var runningDots = true
    @AppStorage(SettingsKey.notificationBadges) private var notificationBadges = true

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
                Toggle("Launchpad", isOn: $showLaunchpad)
                Toggle("Downloads", isOn: $showDownloads)
                Toggle("Documents", isOn: $showDocuments)
                Toggle("Minimised windows", isOn: $showMinimised)
                Toggle("Applications folder", isOn: $showApplications)
                Toggle("Show recent apps", isOn: $showRecent)
                if showRecent {
                    Picker("Recent apps", selection: $recentCount) {
                        ForEach(1...RingModel.Options.maxRecentCount, id: \.self) { Text("\($0)").tag($0) }
                    }
                    .fixedSize()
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
            } header: {
                Text("Contents")
            } footer: {
                Text("Drag icons to reorder, drag one off the ring to remove it, drop an app from Finder to add it.")
            }
            Section("Hub") {
                LabeledContent {
                    Picker("Centre shows", selection: $statsStyle) {
                        ForEach(HubStatsStyle.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                } label: {
                    Text("Centre shows")
                    Text("Live memory and GPU as fluid, or CPU, GPU and RAM as percentages. Updates only while the ring is open.")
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
