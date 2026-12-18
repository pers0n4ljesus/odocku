import Foundation
import OdockuCore

/// Moves, copies, and trashes files off the main actor.
public protocol FileTransferService: Sendable {
    func transfer(
        _ urls: [URL], to destinationFolder: URL, explicitOperation: FileTransferOperation?, optionPressed: Bool
    ) async -> FileTransferOutcome
    func moveToTrash(_ urls: [URL]) async -> FileTransferOutcome
    func createFolder(named baseName: String, in parentFolder: URL) async -> URL?
}
