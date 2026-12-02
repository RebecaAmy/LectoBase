import XCTest
import SwiftData
@testable import LectoBase

/// The v1 schema, frozen as shipped at commit 59d1224. Never edit.
enum V1Schema: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [Patient.self, Word.self, ExerciseSession.self, AppSettings.self] }

    @Model final class Patient {
        var id: UUID
        var firstName: String
        var lastName: String
        var age: Int
        var displayName: String
        var createdAt: Date
        @Relationship(deleteRule: .cascade, inverse: \ExerciseSession.patient)
        var sessions: [ExerciseSession] = []
        init(firstName: String, lastName: String, age: Int, displayName: String) {
            id = UUID(); self.firstName = firstName; self.lastName = lastName
            self.age = age; self.displayName = displayName; createdAt = .now
        }
    }

    @Model final class Word {
        var id: UUID
        var text: String
        var emoji: String
        var createdAt: Date
        init(text: String, emoji: String) { id = UUID(); self.text = text; self.emoji = emoji; createdAt = .now }
    }

    @Model final class ExerciseSession {
        var id: UUID
        var date: Date
        var skillRaw: String
        var total: Int
        var correct: Int
        var correctWithoutHint: Int
        var results: [WordResult]
        var patient: Patient?
        init(date: Date) {
            id = UUID(); self.date = date; skillRaw = "ordenaLetras"; total = 1; correct = 1; correctWithoutHint = 0
            results = [WordResult(word: "SOL", emoji: "☀️", placed: "SOL", isCorrect: true, usedHint: true)]
        }
    }

    @Model final class AppSettings {
        var wordsPerSession: Int = 10
        var didSeedWords: Bool = false
        init() {}
    }
}

@MainActor
final class MigrationTests: XCTestCase {
    func testV1StoreOpensWithAllData() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("v1.store")

        do {
            let v1 = try ModelContainer(for: Schema(versionedSchema: V1Schema.self),
                                        configurations: ModelConfiguration(url: url))
            let ctx = v1.mainContext
            let p = V1Schema.Patient(firstName: "Lucía", lastName: "Pérez", age: 7, displayName: "Lucía")
            ctx.insert(p)
            for i in 0..<2 {
                let s = V1Schema.ExerciseSession(date: Date(timeIntervalSince1970: 1_800_000_000 + Double(i)))
                ctx.insert(s)
                s.patient = p
            }
            ctx.insert(V1Schema.Word(text: "SOL", emoji: "☀️"))
            ctx.insert(V1Schema.Word(text: "PAN", emoji: "🍞"))
            let settings = V1Schema.AppSettings()
            settings.wordsPerSession = 7
            settings.didSeedWords = true
            ctx.insert(settings)
            try ctx.save()
        }

        let container = try ModelContainerFactory.make(url: url)
        let ctx = container.mainContext
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Patient>()), 1)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<ExerciseSession>()), 2)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Word>()), 2)
        let settings = AppSettings.current(in: ctx)
        XCTAssertEqual(settings.wordsPerSession, 7)
        XCTAssertEqual(settings.sentencesPerSession, 10)
        XCTAssertFalse(settings.didSeedSentences)
        let patient = try XCTUnwrap(try ctx.fetch(FetchDescriptor<Patient>()).first)
        XCTAssertEqual(patient.sentenceLevel, 1)
        XCTAssertFalse(patient.sentencePunctuation)
        XCTAssertEqual(patient.sessions.count, 2)
        XCTAssertTrue(patient.sessions.allSatisfy { $0.level == nil && $0.punctuation == nil })
        XCTAssertEqual(patient.sessions.first?.results.first?.word, "SOL")
    }
}
