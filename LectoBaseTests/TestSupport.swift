import Foundation
@testable import LectoBase

/// Deterministic RNG for tests.
struct SeededRNG: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

extension OrderPuzzle {
    /// Places pool tiles so the slots spell `text` (must be a permutation of the word's letters).
    mutating func fill(_ text: String) {
        for (slot, letter) in text.enumerated() where letter != "_" {
            guard let tile = poolTiles.first(where: { $0.text == String(letter) }) else { continue }
            place(tileID: tile.id, inSlot: slot)
        }
    }
}
