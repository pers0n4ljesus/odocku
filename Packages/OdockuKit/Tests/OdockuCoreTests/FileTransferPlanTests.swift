import Foundation
import Testing

@testable import OdockuCore

@Suite("FileTransferPlan")
struct FileTransferPlanTests {
    @Test func operationFollowsFinderDragSemantics() {
        #expect(FileTransferPlan.operation(optionPressed: false, sameVolume: true) == .move)
        #expect(FileTransferPlan.operation(optionPressed: false, sameVolume: false) == .copy)
        #expect(FileTransferPlan.operation(optionPressed: true, sameVolume: true) == .copy)
        #expect(FileTransferPlan.operation(optionPressed: true, sameVolume: false) == .copy)
    }

    @Test func canTransferRejectsSelfDescendantAndSameFolderMove() {
        let downloads = URL(fileURLWithPath: "/Users/test/Downloads")
        let docs = URL(fileURLWithPath: "/Users/test/Documents")
        let fileInDownloads = URL(fileURLWithPath: "/Users/test/Downloads/report.pdf")
        let subfolder = URL(fileURLWithPath: "/Users/test/Downloads/Archive")
        let nestedSubfolder = URL(fileURLWithPath: "/Users/test/Downloads/Archive/2026")
        let siblingPrefix = URL(fileURLWithPath: "/Users/test/DownloadsExtra")

        // Moving into same folder is a no-op; copying into same folder is allowed (gets " copy").
        #expect(!FileTransferPlan.canTransfer(source: fileInDownloads, into: downloads, operation: .move))
        #expect(FileTransferPlan.canTransfer(source: fileInDownloads, into: downloads, operation: .copy))

        // Normal move/copy to another folder or subfolder is allowed.
        #expect(FileTransferPlan.canTransfer(source: fileInDownloads, into: docs, operation: .move))
        #expect(FileTransferPlan.canTransfer(source: fileInDownloads, into: docs, operation: .copy))
        #expect(FileTransferPlan.canTransfer(source: fileInDownloads, into: subfolder, operation: .move))

        // Dropping a folder into itself or its own descendant is rejected for both move and copy.
        #expect(!FileTransferPlan.canTransfer(source: subfolder, into: subfolder, operation: .move))
        #expect(!FileTransferPlan.canTransfer(source: subfolder, into: subfolder, operation: .copy))
        #expect(!FileTransferPlan.canTransfer(source: subfolder, into: nestedSubfolder, operation: .move))
        #expect(!FileTransferPlan.canTransfer(source: subfolder, into: nestedSubfolder, operation: .copy))

        // Sibling with a shared path prefix ("Downloads" vs "DownloadsExtra") is NOT a descendant.
        #expect(FileTransferPlan.canTransfer(source: downloads, into: siblingPrefix, operation: .move))
        #expect(FileTransferPlan.canTransfer(source: downloads, into: siblingPrefix, operation: .copy))

        // Non-file URLs are rejected.
        let web = URL(string: "https://example.com/file.pdf")!
        #expect(!FileTransferPlan.canTransfer(source: web, into: downloads, operation: .copy))
    }

    @Test func uniqueDestinationURLAvoidsCollisionsFinderStyle() {
        let dest = URL(fileURLWithPath: "/Users/test/Documents")

        // No collision: keeps original filename.
        let photo = URL(fileURLWithPath: "/Users/test/Downloads/photo.png")
        let noCollision = FileTransferPlan.uniqueDestinationURL(for: photo, in: dest) { _ in false }
        #expect(noCollision.lastPathComponent == "photo.png")

        // Single collision: appends " copy" before extension.
        let existing1: Set<String> = ["photo.png"]
        let copy1 = FileTransferPlan.uniqueDestinationURL(for: photo, in: dest) {
            existing1.contains($0.lastPathComponent)
        }
        #expect(copy1.lastPathComponent == "photo copy.png")

        // Multiple collisions: appends " copy 2", " copy 3", ...
        let existing2: Set<String> = ["photo.png", "photo copy.png", "photo copy 2.png"]
        let copy3 = FileTransferPlan.uniqueDestinationURL(for: photo, in: dest) {
            existing2.contains($0.lastPathComponent)
        }
        #expect(copy3.lastPathComponent == "photo copy 3.png")

        // Extensionless folder or file.
        let folder = URL(fileURLWithPath: "/Users/test/Downloads/Notes")
        let existingFolder1: Set<String> = ["Notes"]
        let folderCopy1 = FileTransferPlan.uniqueDestinationURL(for: folder, in: dest) {
            existingFolder1.contains($0.lastPathComponent)
        }
        #expect(folderCopy1.lastPathComponent == "Notes copy")

        let existingFolder2: Set<String> = ["Notes", "Notes copy"]
        let folderCopy2 = FileTransferPlan.uniqueDestinationURL(for: folder, in: dest) {
            existingFolder2.contains($0.lastPathComponent)
        }
        #expect(folderCopy2.lastPathComponent == "Notes copy 2")
    }

    @Test func uniqueNewFolderURLFollowsFinderNumbering() {
        let parent = URL(fileURLWithPath: "/Users/test/Documents")

        let first = FileTransferPlan.uniqueNewFolderURL(in: parent) { _ in false }
        #expect(first.lastPathComponent == "untitled folder")

        let existing1: Set<String> = ["untitled folder"]
        let second = FileTransferPlan.uniqueNewFolderURL(in: parent) {
            existing1.contains($0.lastPathComponent)
        }
        #expect(second.lastPathComponent == "untitled folder 2")

        let existing2: Set<String> = ["untitled folder", "untitled folder 2", "untitled folder 3"]
        let fourth = FileTransferPlan.uniqueNewFolderURL(in: parent) {
            existing2.contains($0.lastPathComponent)
        }
        #expect(fourth.lastPathComponent == "untitled folder 4")
    }
}
