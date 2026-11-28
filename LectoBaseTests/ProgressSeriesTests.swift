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
}
