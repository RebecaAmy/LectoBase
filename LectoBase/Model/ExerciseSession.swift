import Foundation
import SwiftData

/// One word's outcome inside a session. Holds its own copy of the word so
/// editing or deleting the word list never changes history.
struct WordResult: Codable, Hashable, Sendable {
    var word: String
    var emoji: String
    var placed: String
    var isCorrect: Bool
    var usedHint: Bool
}

@Model
final class ExerciseSession {
    var id: UUID
    var date: Date
    var skillRaw: String
    var total: Int
    var correct: Int
    var correctWithoutHint: Int
    var results: [WordResult]
    var patient: Patient?
    /// Sentence level played (nil for letters sessions and v1 history).
    var level: Int? = nil
    /// Punctuation setting played (nil for letters sessions and v1 history).
    var punctuation: Bool? = nil

    init(id: UUID = UUID(), date: Date, skill: Skill, total: Int, correct: Int, correctWithoutHint: Int, results: [WordResult],
         level: Int? = nil, punctuation: Bool? = nil) {
        self.id = id
        self.date = date
        self.skillRaw = skill.rawValue
        self.total = total
        self.correct = correct
        self.correctWithoutHint = correctWithoutHint
        self.results = results
        self.level = level
        self.punctuation = punctuation
    }

    var skill: Skill { Skill(rawValue: skillRaw) ?? .ordenaLetras }
}
