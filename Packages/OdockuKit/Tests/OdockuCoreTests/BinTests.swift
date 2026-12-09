import Foundation
import Testing

@testable import OdockuCore

@Suite("Bin")
struct BinTests {
    @Test func subtitle() {
        #expect(BinText.subtitle(count: nil) == nil)
        #expect(BinText.subtitle(count: 0) == "Empty")
        #expect(BinText.subtitle(count: 1) == "1 item")
        #expect(BinText.subtitle(count: 24) == "24 items")
    }

    @Test func eraseMessage() {
        #expect(BinText.eraseMessage(count: 24) == "Permanently erase 24 items in the Bin?")
        #expect(BinText.eraseMessage(count: 1) == "Permanently erase 1 item in the Bin?")
        #expect(BinText.eraseMessage(count: nil) == "Permanently erase the items in the Bin?")
        #expect(BinText.eraseMessage(count: 0) == "Permanently erase the items in the Bin?")
    }

    @Test func dropClassification() {
        let file = URL(filePath: "/Users/a/doc.txt")
        let disk = URL(filePath: "/Volumes/USB")
        let boot = URL(filePath: "/")
        let internalVol = URL(filePath: "/System/Volumes/Data")
        let actions = BinDrop.classify([
            .init(url: file, isVolume: false, isEjectable: false),
            .init(url: disk, isVolume: true, isEjectable: true),
            .init(url: boot, isVolume: true, isEjectable: true),
            .init(url: internalVol, isVolume: true, isEjectable: false),
            .init(url: URL(filePath: "/Volumes/Root"), isVolume: true, isEjectable: true, isRoot: true),
            .init(url: URL(filePath: "/Volumes/Internal"), isVolume: true, isEjectable: true, isInternal: true),
            .init(url: URL(string: "https://example.com/a")!, isVolume: false, isEjectable: false),
        ])
        #expect(actions == [.trash(file), .eject(disk)])
    }
}
