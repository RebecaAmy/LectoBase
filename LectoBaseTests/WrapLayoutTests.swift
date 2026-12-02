import XCTest
@testable import LectoBase

final class WrapLayoutTests: XCTestCase {
    /// Letter tiles are sized to exactly fill the row; floating-point sums must not push the last one onto a new line.
    func testExactFitStaysOnOneLine() {
        for (width, count) in [(1032.0, 10), (980.0, 9), (820.0, 10), (1180.0, 10)] {
            let available = CGFloat(width) - TileMetrics.sidePadding
            let size = max(44, min(110, (available - CGFloat(count - 1) * TileMetrics.spacing) / CGFloat(count)))
            let rows = WrapLayout.rows(widths: Array(repeating: size, count: count), maxWidth: available, spacing: TileMetrics.spacing)
            XCTAssertEqual(rows.count, 1, "width \(width), \(count) letters")
        }
    }

    func testWrapsWhenTooWide() {
        XCTAssertEqual(WrapLayout.rows(widths: [60, 60, 60], maxWidth: 140, spacing: 14), [[0, 1], [2]])
    }
}
