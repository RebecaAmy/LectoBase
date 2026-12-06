import XCTest
@testable import LectoBase

final class OrderPuzzleTests: XCTestCase {
    func make(_ word: String, seed: UInt64 = 1) -> OrderPuzzle {
        var rng = SeededRNG(seed: seed)
        return OrderPuzzle(item: .word(WordEntry(text: word, emoji: "🏠")), rng: &rng)
    }

    func testScrambleNeverEqualsWord() {
        for seed in 0..<200 {
            let p = make("CASA", seed: UInt64(seed))
            XCTAssertNotEqual(p.tiles.map(\.text).joined(), "CASA", "seed \(seed)")
            XCTAssertEqual(p.tiles.map(\.text).sorted(), "CASA".map(String.init).sorted())
        }
        let same = make("AA")
        XCTAssertEqual(same.tiles.map(\.text).joined(), "AA")
    }

    func testAccentedWordTiles() {
        let p = make("CAMIÓN")
        XCTAssertEqual(p.tiles.count, 6)
        XCTAssertEqual(p.slots.count, 6)
        XCTAssertTrue(p.tiles.contains { $0.text == "Ó" })
    }

    func testRepeatedLettersInterchangeable() {
        var p = make("CASA")
        let aTiles = p.tiles.filter { $0.text == "A" }
        let c = p.tiles.first { $0.text == "C" }!, s = p.tiles.first { $0.text == "S" }!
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

    func testRepeatedPiecesAreInterchangeable() {
        let item = PuzzleItem(kind: .sentence, pieces: ["el", "niño", "y", "el", "perro"], emoji: "👦🐶")
        var rng = SeededRNG(seed: 3)
        var p = OrderPuzzle(item: item, rng: &rng)
        let els = p.tiles.filter { $0.text == "el" }
        p.place(tileID: els[1].id, inSlot: 0)
        p.place(tileID: els[0].id, inSlot: 3)
        for (slot, word) in [(1, "niño"), (2, "y"), (4, "perro")] {
            p.place(tileID: p.poolTiles.first { $0.text == word }!.id, inSlot: slot)
        }
        XCTAssertTrue(p.isCorrect)
    }
}
