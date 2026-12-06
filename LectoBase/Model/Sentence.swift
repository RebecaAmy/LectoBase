import Foundation
import SwiftData

@Model
final class Sentence {
    var id: UUID
    /// Lowercase, canonical spacing (see `SentenceRules.normalize`).
    var text: String
    /// 1–4 emojis, no spaces. Shown as the hint.
    var emojis: String
    /// 1–5.
    var level: Int
    var createdAt: Date

    init(id: UUID = UUID(), text: String, emojis: String, level: Int, createdAt: Date = .now) {
        self.id = id
        self.text = text
        self.emojis = emojis
        self.level = level
        self.createdAt = createdAt
    }

    var entry: SentenceEntry { SentenceEntry(text: text, emojis: emojis, level: level) }
}
