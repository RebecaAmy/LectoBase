import Foundation
import SwiftData

enum SessionRecorder {
    /// Saves a finished *Ordena las letras* round to the patient's history.
    @MainActor
    @discardableResult
    static func save(round: LetterGameRound, patient: Patient, date: Date, in context: ModelContext) throws -> ExerciseSession {
        precondition(round.isFinished, "Only finished rounds are saved")
        let summary = round.summary
        let session = ExerciseSession(date: date, skill: .ordenaLetras, total: summary.total, correct: summary.correct,
                                      correctWithoutHint: summary.correctWithoutHint, results: round.results)
        context.insert(session)
        session.patient = patient
        try context.save()
        return session
    }
}
