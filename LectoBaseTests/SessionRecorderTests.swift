import XCTest
import SwiftData
@testable import LectoBase

@MainActor
final class SessionRecorderTests: XCTestCase {
    func finishedRound() -> LetterGameRound {
        var rng = SeededRNG(seed: 11)
        var round = LetterGameRound(words: [WordEntry(text: "SOL", emoji: "☀️"),
                                            WordEntry(text: "PAN", emoji: "🍞"),
                                            WordEntry(text: "OSO", emoji: "🐻")], rng: &rng)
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
        let session = try SessionRecorder.save(round: finishedRound(), patient: patient, date: date, in: context)
        XCTAssertEqual(session.skill, .ordenaLetras)
        XCTAssertEqual([session.total, session.correct, session.correctWithoutHint], [3, 2, 1])
        XCTAssertEqual(session.results.count, 3)
        XCTAssertEqual(session.date, date)
        XCTAssertTrue(session.patient === patient)
    }

    func testSessionAppearsInPatientHistory() throws {
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        let patient = Patient(firstName: "Mateo", lastName: "Gil", age: 9, displayName: "Mateo")
        context.insert(patient)
        _ = try SessionRecorder.save(round: finishedRound(), patient: patient, date: .now, in: context)
        let fetched = try context.fetch(FetchDescriptor<Patient>()).first
        XCTAssertEqual(fetched?.sessions.count, 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ExerciseSession>()), 1)
    }
}
