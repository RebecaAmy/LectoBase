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

    init(id: UUID = UUID(), date: Date, skill: Skill, total: Int, correct: Int, correctWithoutHint: Int, results: [WordResult]) {
        self.id = id
        self.date = date
        self.skillRaw = skill.rawValue
        self.total = total
        self.correct = correct
        self.correctWithoutHint = correctWithoutHint
        self.results = results
    }

    var skill: Skill { Skill(rawValue: skillRaw) ?? .ordenaLetras }
}
