import XCTest
@testable import LectoBase

final class DropTargetingTests: XCTestCase {
    func frame(_ i: Int) -> CGRect { CGRect(x: 100 + CGFloat(i) * 124, y: 300, width: 110, height: 110) }

    func testPicksNearestSlot() {
        let frames = Dictionary(uniqueKeysWithValues: (0..<3).map { ($0, frame($0)) })
        XCTAssertEqual(DropTargeting.slot(at: CGPoint(x: frame(1).midX, y: 350), frames: frames, slotCount: 3), 1)
        XCTAssertNil(DropTargeting.slot(at: CGPoint(x: 50, y: 900), frames: frames, slotCount: 3))
    }

    func testIgnoresStaleSlotsFromLongerWord() {
        // Frames left over from a 6-letter word; the current word has 3 slots,
        // and the stale slot 3 overlaps the right edge of slot 2.
        var frames = Dictionary(uniqueKeysWithValues: (0..<6).map { ($0, frame($0)) })
        frames[3] = frame(2).offsetBy(dx: 60, dy: 0)
        let point = CGPoint(x: frame(2).maxX - 5, y: 350)
        XCTAssertEqual(DropTargeting.slot(at: point, frames: frames, slotCount: 3), 2)
    }
}
