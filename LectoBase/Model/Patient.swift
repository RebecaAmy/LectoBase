import Foundation
import SwiftData

@Model
final class Patient {
    var id: UUID
    var firstName: String
    var lastName: String
    var age: Int
    /// What Paciente mode shows. Defaults to the first name.
    var displayName: String
    var createdAt: Date
    /// Sentence level 1–5 for *Ordenar las palabras*.
    var sentenceLevel: Int = 1
    /// Whether punctuation marks are pieces in *Ordenar las palabras*.
    var sentencePunctuation: Bool = false
    @Relationship(deleteRule: .cascade, inverse: \ExerciseSession.patient)
    var sessions: [ExerciseSession] = []

    init(id: UUID = UUID(), firstName: String, lastName: String, age: Int, displayName: String, createdAt: Date = .now) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.age = age
        self.displayName = displayName
        self.createdAt = createdAt
    }

    var fullName: String { "\(firstName) \(lastName)" }
}
