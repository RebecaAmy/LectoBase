import XCTest
@testable import LectoBase

final class ProgressSeriesTests: XCTestCase {
    func session(_ day: Double, _ skill: Skill = .ordenaLetras, total: Int = 10, correct: Int, noHint: Int) -> ExerciseSession {
        ExerciseSession(date: Date(timeIntervalSince1970: 1_800_000_000 + day * 86_400), skill: skill,
                        total: total, correct: correct, correctWithoutHint: noHint, results: [])
    }

    func testPercentages() {
        let points = ProgressSeries.points(for: .ordenaLetras, sessions: [session(0, correct: 8, noHint: 6)])
        XCTAssertEqual(points.map(\.percentCorrect), [80])
        XCTAssertEqual(points.map(\.percentCorrectWithoutHint), [60])
    }

    func testFiltersBySkillAndSortsByDate() {
        let sessions = [session(2, correct: 5, noHint: 5), session(0, correct: 1, noHint: 1),
                        session(1, .ordenarPalabras, correct: 9, noHint: 9)]
        let points = ProgressSeries.points(for: .ordenaLetras, sessions: sessions)
        XCTAssertEqual(points.map(\.percentCorrect), [10, 50])
        XCTAssertEqual(ProgressSeries.points(for: .concienciaSilabica, sessions: sessions), [])
    }

    func testZeroTotalIsZeroPercent() {
        let points = ProgressSeries.points(for: .ordenaLetras, sessions: [session(0, total: 0, correct: 0, noHint: 0)])
        XCTAssertEqual(points.first?.percentCorrect, 0)
    }

    func testLevelMarks() {
        func s(_ day: Double, _ level: Int?, _ skill: Skill = .ordenarPalabras) -> ExerciseSession {
            ExerciseSession(date: Date(timeIntervalSince1970: 1_800_000_000 + day * 86_400), skill: skill,
                            total: 1, correct: 1, correctWithoutHint: 1, results: [], level: level)
        }
        let sessions = [s(4, 1), s(0, 1), s(2, 2), s(1, 1), s(3, 2), s(2.5, nil), s(0.5, 4, .ordenaLetras)]
        let date = { (day: Double) in Date(timeIntervalSince1970: 1_800_000_000 + day * 86_400) }
        XCTAssertEqual(ProgressSeries.levelMarks(for: .ordenarPalabras, sessions: sessions),
                       [LevelMark(date: date(0), level: 1), LevelMark(date: date(2), level: 2), LevelMark(date: date(4), level: 1)])
        XCTAssertEqual(ProgressSeries.levelMarks(for: .ordenaLetras, sessions: [s(0, nil, .ordenaLetras)]), [])
    }
}
