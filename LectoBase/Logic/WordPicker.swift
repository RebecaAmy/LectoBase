import Foundation

enum WordPicker {
    /// `count` distinct words at random, or all of them (shuffled) when the list is shorter.
    static func pick<G: RandomNumberGenerator>(from words: [WordEntry], count: Int, rng: inout G) -> [WordEntry] {
        Array(words.shuffled(using: &rng).prefix(max(0, count)))
    }
}
