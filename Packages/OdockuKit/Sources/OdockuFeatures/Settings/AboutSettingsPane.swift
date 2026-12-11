import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Settings › About. User decisions 2026-12-10/11: icon, name, version, Check for Updates (Sparkle), Show welcome
/// guide again, Feedback (opens a prefilled GitHub issue), one License link row and the Sparkle credit.
struct AboutSettingsPane: View {
    private let version = AppVersion(infoDictionary: Bundle.main.infoDictionary)
    @Environment(\.openURL) private var openURL
    private static let repositoryURL = URL(string: FeedbackLink.repository)!
    private static let sparkleURL = URL(string: "https://sparkle-project.org")!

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
                        if let url = FeedbackLink.url(version: version, macOS: macOSVersion) { openURL(url) }
                    }
                }
            }
            Section {
                if let updater = AppCoordinator.shared.updater {
                    LabeledContent("Updates") {
                        Button("Check for Updates…") { updater.checkForUpdates() }
                            .disabled(!updater.canCheckForUpdates)
                    }
                }
                LabeledContent("License") {
                    Link("GPL-3.0 · Source on GitHub", destination: Self.repositoryURL)
                }
                LabeledContent("Acknowledgements") {
                    Link("Updates by Sparkle", destination: Self.sparkleURL)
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
