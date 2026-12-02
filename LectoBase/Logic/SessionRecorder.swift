import Foundation
import SwiftData

enum SessionRecorder {
    /// Saves a finished round to the patient's history. `level` and `punctuation`
    /// are what a sentence round was played with (nil for letters).
    @MainActor
    @discardableResult
    static func save(round: GameRound, skill: Skill, patient: Patient, level: Int? = nil, punctuation: Bool? = nil,
                     date: Date, in context: ModelContext) throws -> ExerciseSession {
        precondition(round.isFinished, "Only finished rounds are saved")
        let summary = round.summary
        let session = ExerciseSession(date: date, skill: skill, total: summary.total, correct: summary.correct,
                                      correctWithoutHint: summary.correctWithoutHint, results: round.results,
                                      level: level, punctuation: punctuation)
        context.insert(session)
        session.patient = patient
        try context.save()
        return session
    }
}
