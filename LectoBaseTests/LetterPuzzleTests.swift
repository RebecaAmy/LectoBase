import XCTest
@testable import LectoBase

final class LetterPuzzleTests: XCTestCase {
    func make(_ word: String, seed: UInt64 = 1) -> LetterPuzzle {
        var rng = SeededRNG(seed: seed)
        return LetterPuzzle(word: word, emoji: "🏠", rng: &rng)
    }

    func testScrambleNeverEqualsWord() {
        for seed in 0..<200 {
            let p = make("CASA", seed: UInt64(seed))
            XCTAssertNotEqual(String(p.tiles.map(\.letter)), "CASA", "seed \(seed)")
            XCTAssertEqual(p.tiles.map(\.letter).sorted(), Array("CASA").sorted())
        }
        let same = make("AA")
        XCTAssertEqual(String(same.tiles.map(\.letter)), "AA")
    }

    func testAccentedWordTiles() {
        let p = make("CAMIÓN")
        XCTAssertEqual(p.tiles.count, 6)
        XCTAssertEqual(p.slots.count, 6)
        XCTAssertTrue(p.tiles.contains { $0.letter == "Ó" })
    }

    func testRepeatedLettersInterchangeable() {
        var p = make("CASA")
        let aTiles = p.tiles.filter { $0.letter == "A" }
        let c = p.tiles.first { $0.letter == "C" }!, s = p.tiles.first { $0.letter == "S" }!
        p.place(tileID: c.id, inSlot: 0); p.place(tileID: s.id, inSlot: 2)
        p.place(tileID: aTiles[1].id, inSlot: 1); p.place(tileID: aTiles[0].id, inSlot: 3)
        XCTAssertTrue(p.isCorrect)
        p.place(tileID: aTiles[0].id, inSlot: 1) // swap the two A's
        XCTAssertEqual(p.placedText, "CASA")
        XCTAssertTrue(p.isCorrect)
    }

    func testIncompleteIsIncorrect() {
        var p = make("CASA")
        p.fill("CAS_")
        XCTAssertFalse(p.isCorrect)
        XCTAssertEqual(p.placedText, "CAS_")
        XCTAssertEqual(p.poolTiles.count, 1)
    }

    func testWrongOrderIsIncorrect() {
        var p = make("CASA")
        p.fill("SACA")
        XCTAssertFalse(p.isCorrect)
        XCTAssertEqual(p.placedText, "SACA")
    }

    func testPlaceOnOccupiedSlotSwaps() {
        var p = make("SOL")
        let t = p.tiles
        p.place(tileID: t[0].id, inSlot: 0)
        p.place(tileID: t[1].id, inSlot: 1)
        // slot-to-slot: tile in slot 0 dropped on slot 1 → occupant of slot 1 moves to slot 0
        p.place(tileID: t[0].id, inSlot: 1)
        XCTAssertEqual(p.slots, [t[1].id, t[0].id, nil])
        // pool-to-slot: occupant goes back to the pool
        p.place(tileID: t[2].id, inSlot: 0)
        XCTAssertEqual(p.slots, [t[2].id, t[0].id, nil])
        XCTAssertEqual(p.poolTiles.map(\.id), [t[1].id])
        XCTAssertEqual(p.tile(inSlot: 1)?.id, t[0].id)
    }

    func testRemoveReturnsToPool() {
        var p = make("SOL")
        let t = p.tiles
        p.place(tileID: t[0].id, inSlot: 2)
        XCTAssertEqual(p.poolTiles.count, 2)
        p.removeTile(fromSlot: 2)
        XCTAssertEqual(p.slots, [nil, nil, nil])
        XCTAssertEqual(p.poolTiles.map(\.id), t.map(\.id), "pool keeps original scrambled order")
    }
}
