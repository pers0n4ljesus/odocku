import OdockuCore
import SwiftUI

/// Settings › Ring. Only the hub choice for now; the rest lands in M6.
struct RingSettingsPane: View {
    @AppStorage(SettingsKey.hubStatsStyle) private var statsStyle: HubStatsStyle = .default

    @AppStorage(SettingsKey.notificationBadges) private var notificationBadges = true

    var body: some View {
        Form {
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
                Toggle("Notification badges", isOn: $notificationBadges)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Ring")
    }
}
