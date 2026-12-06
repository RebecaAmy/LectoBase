import Foundation

enum WordPicker {
    /// `count` distinct items at random, or all of them (shuffled) when the list is shorter.
    static func pick<T, G: RandomNumberGenerator>(from items: [T], count: Int, rng: inout G) -> [T] {
        Array(items.shuffled(using: &rng).prefix(max(0, count)))
    }
}

enum SentencePicker {
    /// `count` sentences of `level` at random; empty when the level has none.
    static func pick<G: RandomNumberGenerator>(from sentences: [SentenceEntry], level: Int, count: Int, rng: inout G) -> [SentenceEntry] {
        WordPicker.pick(from: sentences.filter { $0.level == level }, count: count, rng: &rng)
    }
}
