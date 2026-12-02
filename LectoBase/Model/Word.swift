import Foundation
import SwiftData

@Model
final class Word {
    var id: UUID
    /// Uppercase, NFC-normalized (see `WordRules.normalize`).
    var text: String
    var emoji: String
    var createdAt: Date

    init(id: UUID = UUID(), text: String, emoji: String, createdAt: Date = .now) {
        self.id = id
        self.text = text
        self.emoji = emoji
        self.createdAt = createdAt
    }
}
