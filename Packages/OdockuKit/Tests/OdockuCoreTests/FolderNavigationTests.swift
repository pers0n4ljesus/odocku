import Foundation
import Testing

@testable import OdockuCore

@Suite("FolderNavigation")
struct FolderNavigationTests {
    private let root = URL(fileURLWithPath: "/Users/test/Downloads")
    private let subA = URL(fileURLWithPath: "/Users/test/Downloads/Projects")
    private let subB = URL(fileURLWithPath: "/Users/test/Downloads/Projects/Odocku")
    private let subC = URL(fileURLWithPath: "/Users/test/Downloads/Projects/Odocku/Assets")
    private let other = URL(fileURLWithPath: "/Users/test/Downloads/Archive")

    @Test func startsAtRootWithEmptyHistory() {
        let nav = FolderNavigation(rootFolder: root, rootName: "Downloads")
        #expect(nav.isAtRoot)
        #expect(!nav.canGoBack)
        #expect(!nav.canGoForward)
        #expect(!nav.canGoUp)
        #expect(nav.currentFolder == root.standardizedFileURL)
        #expect(nav.breadcrumbs == [FolderBreadcrumb(url: root.standardizedFileURL, name: "Downloads")])
    }

    @Test func navigateBackForwardAndClearForwardOnNewBranch() {
        var nav = FolderNavigation(rootFolder: root, rootName: "Downloads")

        // Navigating to the current folder is a no-op.
        let sameNav = nav.navigate(to: URL(fileURLWithPath: "/Users/test/Downloads/."))
        #expect(!sameNav)
        #expect(!nav.canGoBack)

        let toA = nav.navigate(to: subA)
        let toB = nav.navigate(to: subB)
        #expect(toA)
        #expect(toB)
        #expect(!nav.isAtRoot)
        #expect(nav.canGoBack)
        #expect(!nav.canGoForward)
        #expect(nav.currentFolder == subB.standardizedFileURL)

        let back1 = nav.goBack()
        #expect(back1 == subA.standardizedFileURL)
        #expect(nav.canGoBack)
        #expect(nav.canGoForward)

        let fwd1 = nav.goForward()
        #expect(fwd1 == subB.standardizedFileURL)
        #expect(!nav.canGoForward)

        let back2 = nav.goBack()
        #expect(back2 == subA.standardizedFileURL)
        // Navigating to a new branch clears forward history.
        let toOther = nav.navigate(to: other)
        #expect(toOther)
        #expect(!nav.canGoForward)
        #expect(nav.backStack == [root.standardizedFileURL, subA.standardizedFileURL])

        let back3 = nav.goBack()
        let back4 = nav.goBack()
        let back5 = nav.goBack()
        #expect(back3 == subA.standardizedFileURL)
        #expect(back4 == root.standardizedFileURL)
        #expect(nav.isAtRoot)
        #expect(back5 == nil)
    }

    @Test func goUpAndJumpUpdateHistory() {
        var nav = FolderNavigation(rootFolder: root, rootName: "Downloads")
        let upAtRoot = nav.goUp()
        #expect(upAtRoot == nil)

        let toC = nav.navigate(to: subC)
        #expect(toC)
        #expect(nav.canGoUp)
        let up1 = nav.goUp()
        let up2 = nav.goUp()
        #expect(up1 == subB.standardizedFileURL)
        #expect(up2 == subA.standardizedFileURL)

        // Jump straight to root from a nested folder.
        let jumped = nav.jump(to: root)
        #expect(jumped)
        #expect(nav.isAtRoot)
        #expect(!nav.canGoUp)
        #expect(nav.canGoBack)
        let backAfterJump = nav.goBack()
        #expect(backAfterJump == subA.standardizedFileURL)
    }

    @Test func breadcrumbsForRootNestedAndOutsideRoot() {
        var nav = FolderNavigation(rootFolder: root, rootName: "Downloads")
        #expect(nav.breadcrumbs.map(\.name) == ["Downloads"])

        nav.navigate(to: subC)
        #expect(
            nav.breadcrumbs == [
                FolderBreadcrumb(url: root.standardizedFileURL, name: "Downloads"),
                FolderBreadcrumb(url: subA.standardizedFileURL, name: "Projects"),
                FolderBreadcrumb(url: subB.standardizedFileURL, name: "Odocku"),
                FolderBreadcrumb(url: subC.standardizedFileURL, name: "Assets"),
            ])

        // Outside root (including shared prefix sibling) appends directly after root.
        let outside = URL(fileURLWithPath: "/Users/test/DownloadsExtra")
        nav.navigate(to: outside)
        #expect(
            nav.breadcrumbs == [
                FolderBreadcrumb(url: root.standardizedFileURL, name: "Downloads"),
                FolderBreadcrumb(url: outside.standardizedFileURL, name: "DownloadsExtra"),
            ])
    }
}
