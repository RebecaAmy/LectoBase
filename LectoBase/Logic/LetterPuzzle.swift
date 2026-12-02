import Foundation

struct LetterTile: Identifiable, Hashable, Sendable {
    let id: Int
    let letter: Character
}

/// One word of *Ordena las letras*: scrambled tiles and the slots they are dragged into.
struct LetterPuzzle: Sendable {
    let word: String
    let emoji: String
    /// All tiles in scrambled order. Tile ids are their index here.
    private(set) var tiles: [LetterTile]
    /// For each slot, the id of the tile placed in it.
    private(set) var slots: [Int?]

    init<G: RandomNumberGenerator>(word: String, emoji: String, rng: inout G) {
        self.word = word
        self.emoji = emoji
        let letters = Array(word)
        var scrambled = letters
        if Set(letters).count >= 2 {
            repeat { scrambled.shuffle(using: &rng) } while scrambled == letters
        }
        tiles = scrambled.enumerated().map { LetterTile(id: $0.offset, letter: $0.element) }
        slots = Array(repeating: nil, count: letters.count)
    }

    /// Tiles not placed in any slot, in their scrambled order.
    var poolTiles: [LetterTile] {
        let placed = Set(slots.compactMap { $0 })
        return tiles.filter { !placed.contains($0.id) }
    }

    func tile(inSlot slot: Int) -> LetterTile? {
        guard slots.indices.contains(slot), let id = slots[slot] else { return nil }
        return tiles[id]
    }

    /// Puts a tile into a slot. An occupant moves to the dragged tile's old slot,
    /// or back to the pool if the dragged tile came from the pool.
    mutating func place(tileID: Int, inSlot target: Int) {
        guard tiles.indices.contains(tileID), slots.indices.contains(target) else { return }
        let source = slots.firstIndex(of: tileID)
        guard source != target else { return }
        let occupant = slots[target]
        slots[target] = tileID
        if let source { slots[source] = occupant }
    }

    mutating func removeTile(fromSlot slot: Int) {
        guard slots.indices.contains(slot) else { return }
        slots[slot] = nil
    }

    /// Letters in the slots, `_` for empty ones.
    var placedText: String {
        String(slots.map { $0.map { tiles[$0].letter } ?? "_" })
    }

    /// Correct only when every slot is filled and the letters spell the word.
    var isCorrect: Bool {
        !slots.contains(nil) && placedText == word
    }
}
