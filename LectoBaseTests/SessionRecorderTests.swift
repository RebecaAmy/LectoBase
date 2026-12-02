import XCTest
import SwiftData
@testable import LectoBase

@MainActor
final class SessionRecorderTests: XCTestCase {
    func finishedRound() -> GameRound {
        var rng = SeededRNG(seed: 11)
        var round = GameRound(items: [WordEntry(text: "SOL", emoji: "☀️"),
                                      WordEntry(text: "PAN", emoji: "🍞"),
                                      WordEntry(text: "OSO", emoji: "🐻")].map(PuzzleItem.word), rng: &rng)
        round.fillCurrent("SOL"); round.continueToNext()
        round.useHint(); round.fillCurrent("PAN"); round.continueToNext()
        round.continueToNext()
        return round
    }

    func testSaveStoresSummaryAndResults() throws {
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        let patient = Patient(firstName: "Lucía", lastName: "Pérez", age: 7, displayName: "Lucía")
        context.insert(patient)
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let session = try SessionRecorder.save(round: finishedRound(), skill: .ordenaLetras, patient: patient, date: date, in: context)
        XCTAssertEqual(session.skill, .ordenaLetras)
        XCTAssertEqual([session.total, session.correct, session.correctWithoutHint], [3, 2, 1])
        XCTAssertEqual(session.results.count, 3)
        XCTAssertEqual(session.date, date)
        XCTAssertTrue(session.patient === patient)
        XCTAssertNil(session.level)
        XCTAssertNil(session.punctuation)
    }

    func testSessionAppearsInPatientHistory() throws {
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        let patient = Patient(firstName: "Mateo", lastName: "Gil", age: 9, displayName: "Mateo")
        context.insert(patient)
        _ = try SessionRecorder.save(round: finishedRound(), skill: .ordenaLetras, patient: patient, date: .now, in: context)
        let fetched = try context.fetch(FetchDescriptor<Patient>()).first
        XCTAssertEqual(fetched?.sessions.count, 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ExerciseSession>()), 1)
    }

    func testSaveSentenceSessionStoresLevelAndPunctuation() throws {
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        let patient = Patient(firstName: "Ana", lastName: "Gil", age: 8, displayName: "Ana")
        context.insert(patient)
        var rng = SeededRNG(seed: 2)
        var round = GameRound(items: [.sentence(SentenceEntry(text: "el sol sale.", emojis: "☀️", level: 3), punctuation: true)], rng: &rng)
        round.continueToNext()
        let session = try SessionRecorder.save(round: round, skill: .ordenarPalabras, patient: patient, level: 3,
                                               punctuation: true, date: .now, in: context)
        XCTAssertEqual(session.skill, .ordenarPalabras)
        XCTAssertEqual(session.level, 3)
        XCTAssertEqual(session.punctuation, true)
        XCTAssertEqual(session.results.first?.word, "el sol sale.")
    }
}
