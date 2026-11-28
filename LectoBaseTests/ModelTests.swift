import XCTest
import SwiftData
@testable import LectoBase

@MainActor
final class ModelTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainerFactory.make(inMemory: true)
    }

    func testSkillOrderAndAvailability() {
        XCTAssertEqual(Skill.allCases.map(\.title),
                       ["Ordena las letras", "Ordenar las palabras", "Conciencia fonológica", "Conciencia silábica"])
        XCTAssertEqual(Skill.allCases.filter(\.isAvailable), [.ordenaLetras])
    }

    func testDeletingPatientDeletesSessions() throws {
        let patient = Patient(firstName: "Lucía", lastName: "Pérez", age: 7, displayName: "Lucía")
        context.insert(patient)
        for _ in 0..<2 {
            let session = ExerciseSession(date: .now, skill: .ordenaLetras, total: 1, correct: 1, correctWithoutHint: 1, results: [])
            context.insert(session)
            session.patient = patient
        }
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ExerciseSession>()), 2)
        context.delete(patient)
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ExerciseSession>()), 0)
    }

    func testSessionKeepsWordCopyAfterWordDeleted() throws {
        let word = Word(text: "CASA", emoji: "🏠")
        context.insert(word)
        let session = ExerciseSession(date: .now, skill: .ordenaLetras, total: 1, correct: 1, correctWithoutHint: 1,
                                      results: [WordResult(word: "CASA", emoji: "🏠", placed: "CASA", isCorrect: true, usedHint: false)])
        context.insert(session)
        try context.save()
        context.delete(word)
        try context.save()
        let fetched = try context.fetch(FetchDescriptor<ExerciseSession>())
        XCTAssertEqual(fetched.first?.results.first?.word, "CASA")
        XCTAssertEqual(fetched.first?.skill, .ordenaLetras)
    }

    func testSettingsSingletonDefaults() throws {
        XCTAssertFalse(AppSettings.exists(in: context))
        let a = AppSettings.current(in: context)
        let b = AppSettings.current(in: context)
        XCTAssertTrue(a === b)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<AppSettings>()), 1)
        XCTAssertEqual(a.wordsPerSession, 10)
        XCTAssertFalse(a.didSeedWords)
        XCTAssertTrue(AppSettings.exists(in: context))
    }
}
