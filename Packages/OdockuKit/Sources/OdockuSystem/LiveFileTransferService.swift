import Foundation
import OdockuCore
import os

/// Live `FileManager`-backed file transfers running off `@MainActor`.
public struct LiveFileTransferService: FileTransferService {
    private static let log = Logger(subsystem: "app.odocku", category: "fileTransfer")

    public init() {}

    public func transfer(
        _ urls: [URL], to destinationFolder: URL, explicitOperation: FileTransferOperation?, optionPressed: Bool
    ) async -> FileTransferOutcome {
        await Task.detached(priority: .userInitiated) {
            let fileURLs = urls.filter(\.isFileURL)
            guard !fileURLs.isEmpty, destinationFolder.isFileURL else {
                return FileTransferOutcome(succeeded: 0, failed: 0)
            }
            let fm = FileManager.default
            var succeeded = 0
            var failed = 0
            for url in fileURLs {
                let operation =
                    explicitOperation
                    ?? FileTransferPlan.operation(
                        optionPressed: optionPressed, sameVolume: Self.isSameVolume(url, destinationFolder))
                guard FileTransferPlan.canTransfer(source: url, into: destinationFolder, operation: operation) else {
                    continue
                }
                let destination = FileTransferPlan.uniqueDestinationURL(for: url, in: destinationFolder) {
                    (try? fm.attributesOfItem(atPath: $0.path)) != nil
                }
                do {
                    switch operation {
                    case .move: try fm.moveItem(at: url, to: destination)
                    case .copy: try fm.copyItem(at: url, to: destination)
                    }
                    succeeded += 1
                } catch {
                    Self.log.error("File \(operation == .move ? "move" : "copy") failed: \(error.localizedDescription)")
                    failed += 1
                }
            }
            return FileTransferOutcome(succeeded: succeeded, failed: failed)
        }.value
    }

    public func moveToTrash(_ urls: [URL]) async -> FileTransferOutcome {
        await Task.detached(priority: .userInitiated) {
            let fileURLs = urls.filter(\.isFileURL)
            guard !fileURLs.isEmpty else { return FileTransferOutcome(succeeded: 0, failed: 0) }
            let fm = FileManager.default
            var succeeded = 0
            var failed = 0
            for url in fileURLs {
                do {
                    try fm.trashItem(at: url, resultingItemURL: nil)
                    succeeded += 1
                } catch {
                    Self.log.error("Move to Bin failed: \(error.localizedDescription)")
                    failed += 1
                }
            }
            return FileTransferOutcome(succeeded: succeeded, failed: failed)
        }.value
    }

    public func createFolder(named baseName: String, in parentFolder: URL) async -> URL? {
        await Task.detached(priority: .userInitiated) {
            guard parentFolder.isFileURL else { return nil }
            let fm = FileManager.default
            let destination = FileTransferPlan.uniqueNewFolderURL(baseName: baseName, in: parentFolder) {
                (try? fm.attributesOfItem(atPath: $0.path)) != nil
            }
            do {
                try fm.createDirectory(at: destination, withIntermediateDirectories: false)
                return destination
            } catch {
                Self.log.error("Create folder failed: \(error.localizedDescription)")
                return nil
            }
        }.value
    }

    private static func isSameVolume(_ source: URL, _ destination: URL) -> Bool {
        let srcID = try? source.resourceValues(forKeys: [.volumeIdentifierKey]).volumeIdentifier
        let dstID = try? destination.resourceValues(forKeys: [.volumeIdentifierKey]).volumeIdentifier
        if let srcID, let dstID {
            return srcID.isEqual(dstID)
        }
        return false
    }
}
