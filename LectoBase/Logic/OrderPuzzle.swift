import Foundation

struct PuzzleTile: Identifiable, Hashable, Sendable {
    let id: Int
    let text: String
}

enum PuzzleKind: Sendable {
    case letters, sentence
}

/// What one puzzle asks for: its pieces in the right order, and its hint.
struct PuzzleItem: Hashable, Sendable {
    let kind: PuzzleKind
    /// The answer, in order.
    let pieces: [String]
    /// The hint: one emoji for a word, 1–4 emojis for a sentence.
    let emoji: String

    static func word(_ entry: WordEntry) -> PuzzleItem {
        PuzzleItem(kind: .letters, pieces: entry.text.map(String.init), emoji: entry.emoji)
    }

    /// Pieces joined for display and history.
    func join(_ pieces: [String]) -> String {
        switch kind {
        case .letters: pieces.joined()
        case .sentence: pieces.joined(separator: " ")
        }
    }

    var text: String { join(pieces) }
}

/// One puzzle of an ordering game: scrambled tiles and the slots they are dragged into.
struct OrderPuzzle: Sendable {
    let item: PuzzleItem
    /// All tiles in scrambled order. Tile ids are their index here.
    private(set) var tiles: [PuzzleTile]
    /// For each slot, the id of the tile placed in it.
    private(set) var slots: [Int?]

    init<G: RandomNumberGenerator>(item: PuzzleItem, rng: inout G) {
        self.item = item
        var scrambled = item.pieces
        if Set(item.pieces).count >= 2 {
            repeat { scrambled.shuffle(using: &rng) } while scrambled == item.pieces
        }
        tiles = scrambled.enumerated().map { PuzzleTile(id: $0.offset, text: $0.element) }
        slots = Array(repeating: nil, count: item.pieces.count)
    }

    /// Tiles not placed in any slot, in their scrambled order.
    var poolTiles: [PuzzleTile] {
        let placed = Set(slots.compactMap { $0 })
        return tiles.filter { !placed.contains($0.id) }
    }

    func tile(inSlot slot: Int) -> PuzzleTile? {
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

    /// Pieces in the slots, `_` for empty ones.
    var placedPieces: [String] {
        slots.map { $0.map { tiles[$0].text } ?? "_" }
    }

    var placedText: String { item.join(placedPieces) }

    /// Correct only when every slot is filled and the pieces are in the right order.
    var isCorrect: Bool {
        !slots.contains(nil) && placedPieces == item.pieces
    }
}
