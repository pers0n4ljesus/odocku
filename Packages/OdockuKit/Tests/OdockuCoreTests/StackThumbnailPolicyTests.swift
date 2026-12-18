import Foundation
import Testing

@testable import OdockuCore

@Suite struct StackThumbnailPolicyTests {
    private let fileEntry = StackEntry(
        url: URL(fileURLWithPath: "/tmp/report.pdf"), name: "report.pdf", isDirectory: false)
    private let dirEntry = StackEntry(
        url: URL(fileURLWithPath: "/tmp/Archive", isDirectory: true), name: "Archive", isDirectory: true)
    private let customFolder = CustomFolder(path: "/tmp/Projects", name: "Projects")

    @Test func disabledByDefaultAndReadsStoredToggle() {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        #expect(!StackThumbnailPolicy.loadEnabled(from: defaults))
        #expect(SettingsSchema.definition(for: SettingsKey.stackFileThumbnails)?.defaultValue == .bool(false))

        defaults.set(true, forKey: SettingsKey.stackFileThumbnails)
        #expect(StackThumbnailPolicy.loadEnabled(from: defaults))

        defaults.set(false, forKey: SettingsKey.stackFileThumbnails)
        #expect(!StackThumbnailPolicy.loadEnabled(from: defaults))
    }

    @Test func thumbnailsFilesOnlyInDocumentAndCustomStacks() {
        #expect(StackThumbnailPolicy.shouldThumbnail(item: .downloads, entry: fileEntry))
        #expect(StackThumbnailPolicy.shouldThumbnail(item: .documents, entry: fileEntry))
        #expect(StackThumbnailPolicy.shouldThumbnail(item: .custom(customFolder), entry: fileEntry))

        #expect(!StackThumbnailPolicy.shouldThumbnail(item: .applications, entry: fileEntry))
        #expect(!StackThumbnailPolicy.shouldThumbnail(item: .settings, entry: fileEntry))
    }

    @Test func skipsDirectoriesInEveryStack() {
        #expect(!StackThumbnailPolicy.shouldThumbnail(item: .downloads, entry: dirEntry))
        #expect(!StackThumbnailPolicy.shouldThumbnail(item: .documents, entry: dirEntry))
        #expect(!StackThumbnailPolicy.shouldThumbnail(item: .custom(customFolder), entry: dirEntry))
        #expect(!StackThumbnailPolicy.shouldThumbnail(item: .applications, entry: dirEntry))
        #expect(!StackThumbnailPolicy.shouldThumbnail(item: .settings, entry: dirEntry))
    }

    @Test func estimatesRGBABytesWithMinimumOnePixelPerAxis() {
        #expect(StackThumbnailPolicy.estimatedBytes(width: 100, height: 80) == 100 * 80 * 4)
        #expect(StackThumbnailPolicy.estimatedBytes(width: 0, height: 50) == 1 * 50 * 4)
        #expect(StackThumbnailPolicy.estimatedBytes(width: -10, height: -5) == 4)
        #expect(StackThumbnailPolicy.cacheByteBudget == 8 * 1024 * 1024)
        #expect(StackThumbnailPolicy.maxConcurrent == 4)
    }
}
