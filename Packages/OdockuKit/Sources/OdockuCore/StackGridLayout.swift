import Foundation

/// Rows and columns of the stack grid; extra rows scroll.
public struct StackGridLayout: Equatable, Sendable {
    public let columns: Int
    public let rows: Int
    public let visibleRows: Int
    public var scrolls: Bool { rows > visibleRows }

    public init(count: Int, maxColumns: Int, maxVisibleRows: Int) {
        let n = max(0, count)
        columns = min(n, max(1, maxColumns))
        rows = columns == 0 ? 0 : (n + columns - 1) / columns
        visibleRows = min(rows, max(1, maxVisibleRows))
    }
}
