import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Settings › About. User decision 2026-12-10: icon, name, version and Send feedback only; Check for Updates
/// arrives with Sparkle (M7); no Licence/Acknowledgements yet. Show welcome guide again reopens onboarding
/// (user decision 2026-12-11).
struct AboutSettingsPane: View {
    private let version = AppVersion(infoDictionary: Bundle.main.infoDictionary)
    @Environment(\.openURL) private var openURL

    var body: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: GlassTokens.Settings.aboutIconSize, height: GlassTokens.Settings.aboutIconSize)
                    VStack(alignment: .leading) {
                        Text("Odocku").font(.title2.bold())
                        Text(version.display)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }
                }
            }
            Section {
                LabeledContent("Welcome guide") {
                    Button("Show welcome guide again") { AppCoordinator.shared.showOnboarding() }
                }
                LabeledContent("Send feedback") {
                    Button("Feedback…") {
                        if let url = FeedbackMail.url(version: version, macOS: macOSVersion) { openURL(url) }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("About")
    }

    private var macOSVersion: String {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
    }
}
