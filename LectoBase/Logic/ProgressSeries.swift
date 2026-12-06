import Foundation

struct ProgressPoint: Identifiable, Equatable {
    let id: UUID
    let date: Date
    let percentCorrect: Double
    let percentCorrectWithoutHint: Double
}

struct LevelMark: Equatable {
    let date: Date
    let level: Int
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

    /// Where a skill's level changed: the first session with a level, and every
    /// session whose level differs from the previous one. Sessions without a level are skipped.
    static func levelMarks(for skill: Skill, sessions: [ExerciseSession]) -> [LevelMark] {
        var marks: [LevelMark] = []
        var previous: Int?
        for s in sessions.filter({ $0.skill == skill }).sorted(by: { $0.date < $1.date }) {
            guard let level = s.level else { continue }
            if level != previous { marks.append(LevelMark(date: s.date, level: level)) }
            previous = level
        }
        return marks
    }

    private static func percent(_ value: Int, of total: Int) -> Double {
        total > 0 ? Double(value) / Double(total) * 100 : 0
    }
}
