import Foundation

struct WordEntry: Hashable, Sendable {
    let text: String
    let emoji: String
}

struct SessionSummary: Equatable, Sendable {
    let total: Int
    let correct: Int
    let correctWithoutHint: Int
    let hintedWords: [String]
}

/// A full *Ordena las letras* session: one puzzle per word, in order.
struct LetterGameRound: Sendable {
    private var puzzles: [LetterPuzzle]
    private var hintUsed: Set<Int> = []
    private(set) var currentIndex = 0
    private(set) var results: [WordResult] = []

    init<G: RandomNumberGenerator>(words: [WordEntry], rng: inout G) {
        puzzles = words.map { LetterPuzzle(word: $0.text, emoji: $0.emoji, rng: &rng) }
    }

    var count: Int { puzzles.count }
    var isFinished: Bool { results.count == puzzles.count }

    /// The puzzle being played; stays on the last one once the round is finished.
    var current: LetterPuzzle {
        puzzles[min(currentIndex, puzzles.count - 1)]
    }

    var hintUsedForCurrent: Bool { hintUsed.contains(currentIndex) }

    mutating func useHint() {
        guard !isFinished else { return }
        hintUsed.insert(currentIndex)
    }

    mutating func place(tileID: Int, inSlot slot: Int) {
        guard !isFinished else { return }
        puzzles[currentIndex].place(tileID: tileID, inSlot: slot)
    }

    mutating func removeTile(fromSlot slot: Int) {
        guard !isFinished else { return }
        puzzles[currentIndex].removeTile(fromSlot: slot)
    }

    /// Records the current word as it is (finished or not) and moves on.
    mutating func continueToNext() {
        guard !isFinished else { return }
        let p = puzzles[currentIndex]
        results.append(WordResult(word: p.word, emoji: p.emoji, placed: p.placedText,
                                  isCorrect: p.isCorrect, usedHint: hintUsedForCurrent))
        if currentIndex < puzzles.count - 1 { currentIndex += 1 }
    }

    var summary: SessionSummary {
        SessionSummary(total: results.count,
                       correct: results.filter(\.isCorrect).count,
                       correctWithoutHint: results.filter { $0.isCorrect && !$0.usedHint }.count,
                       hintedWords: results.filter(\.usedHint).map(\.word))
    }
}
