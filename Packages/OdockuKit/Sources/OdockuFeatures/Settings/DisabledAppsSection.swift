import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI
import UniformTypeIdentifiers

/// Settings › Activation › "Disable in these apps": bundle IDs where mouse buttons and the hot corner pass through.
struct DisabledAppsSection: View {
    // `@AppStorage` has no `[String]` support: mirror the array and write it back (import/reset refresh it).
    @State private var storedIDs: [String] = Self.load()
    private typealias S = GlassTokens.SettingsList

    var body: some View {
        Section {
            ForEach(storedIDs, id: \.self) { id in
                HStack {
                    Image(nsImage: Self.icon(for: id)).resizable().frame(width: S.iconSize, height: S.iconSize)
                    Text(Self.name(for: id))
                    Spacer()
                    Button {
                        storedIDs.removeAll { $0 == id }
                    } label: {
                        Image(systemName: "minus.circle")
                    }
                    .buttonStyle(.borderless)
                    .help("Remove")
                    .accessibilityLabel("Remove \(Self.name(for: id))")
                }
            }
            Button("Add App…", action: addApps)
        } header: {
            Text("Disabled in these apps")
        } footer: {
            Text("Mouse buttons and the hot corner do nothing while one of these apps is in front.")
        }
        .onChange(of: storedIDs) { _, ids in
            if ids != Self.load() { UserDefaults.standard.set(ids, forKey: SettingsKey.disabledApps) }
        }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            let ids = Self.load()
            if ids != storedIDs { storedIDs = ids }
        }
    }

    private static func load() -> [String] { UserDefaults.standard.stringArray(forKey: SettingsKey.disabledApps) ?? [] }

    private func addApps() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = true
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        guard panel.runModal() == .OK else { return }
        let new = panel.urls.compactMap { Bundle(url: $0)?.bundleIdentifier }.filter { !storedIDs.contains($0) }
        storedIDs.append(contentsOf: Array(Set(new)).sorted())
    }

    private static func url(for id: String) -> URL? { NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) }

    private static func name(for id: String) -> String {
        url(for: id).map { FileManager.default.displayName(atPath: $0.path).replacingOccurrences(of: ".app", with: "") }
            ?? id
    }

    private static func icon(for id: String) -> NSImage {
        url(for: id).map { NSWorkspace.shared.icon(forFile: $0.path) } ?? NSWorkspace.shared.icon(for: .application)
    }
}
