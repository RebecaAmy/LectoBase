import Foundation

struct ProgressPoint: Identifiable, Equatable {
    let id: UUID
    let date: Date
    let percentCorrect: Double
    let percentCorrectWithoutHint: Double
}

enum ProgressSeries {
    /// One point per session of `skill`, oldest first.
    static func points(for skill: Skill, sessions: [ExerciseSession]) -> [ProgressPoint] {
        sessions
            .filter { $0.skill == skill }
            .sorted { $0.date < $1.date }
            .map { s in
                ProgressPoint(id: s.id, date: s.date,
                              percentCorrect: percent(s.correct, of: s.total),
                              percentCorrectWithoutHint: percent(s.correctWithoutHint, of: s.total))
            }
    }

    private static func percent(_ value: Int, of total: Int) -> Double {
        total > 0 ? Double(value) / Double(total) * 100 : 0
    }
}
