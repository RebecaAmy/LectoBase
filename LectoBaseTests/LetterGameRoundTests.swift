import XCTest
@testable import LectoBase

final class LetterGameRoundTests: XCTestCase {
    func makeRound() -> LetterGameRound {
        var rng = SeededRNG(seed: 7)
        return LetterGameRound(words: [WordEntry(text: "SOL", emoji: "☀️"),
                                       WordEntry(text: "GATO", emoji: "🐱"),
                                       WordEntry(text: "LUNA", emoji: "🌙")], rng: &rng)
    }

    func testRoundSummary() {
        var round = makeRound()
        XCTAssertEqual(round.currentIndex, 0)
        XCTAssertEqual(round.count, 3)
        round.fillCurrent("SOL")
        round.continueToNext()
        round.useHint()
        round.fillCurrent("GATO")
        round.continueToNext()
        XCTAssertFalse(round.isFinished)
        round.continueToNext() // LUNA left empty
        XCTAssertTrue(round.isFinished)
        XCTAssertEqual(round.summary, SessionSummary(total: 3, correct: 2, correctWithoutHint: 1, hintedWords: ["GATO"]))
        XCTAssertEqual(round.results.map(\.placed), ["SOL", "GATO", "____"])
        XCTAssertEqual(round.results.map(\.usedHint), [false, true, false])
        XCTAssertEqual(round.current.word, "LUNA", "current stays on the last puzzle once finished")
    }

    func testHintFlagIsPerWord() {
        var round = makeRound()
        round.useHint()
        XCTAssertTrue(round.hintUsedForCurrent)
        round.continueToNext()
        XCTAssertFalse(round.hintUsedForCurrent)
    }

    func testContinueAfterFinishDoesNothing() {
        var round = makeRound()
        for _ in 0..<5 { round.continueToNext() }
        XCTAssertEqual(round.results.count, 3)
    }
}

extension LetterGameRound {
    mutating func fillCurrent(_ text: String) {
        for (slot, letter) in text.enumerated() {
            guard let tile = current.poolTiles.first(where: { $0.letter == letter }) else { continue }
            place(tileID: tile.id, inSlot: slot)
        }
    }
}
