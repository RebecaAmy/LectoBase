import XCTest
import SwiftData
@testable import LectoBase

@MainActor
final class BackupTests: XCTestCase {
    func makeContainer() throws -> ModelContainer { try ModelContainerFactory.make(inMemory: true) }

    func populate(_ context: ModelContext) throws {
        AppSettings.current(in: context).wordsPerSession = 7
        context.insert(Word(text: "CASA", emoji: "🏠"))
        context.insert(Word(text: "SOL", emoji: "☀️"))
        for (first, n) in [("Lucía", 2), ("Mateo", 1)] {
            let p = Patient(firstName: first, lastName: "Pérez", age: 7, displayName: first)
            context.insert(p)
            for i in 0..<n {
                let s = ExerciseSession(date: Date(timeIntervalSince1970: 1_800_000_000 + Double(i) * 86_400), skill: .ordenaLetras,
                                        total: 2, correct: 1, correctWithoutHint: 0,
                                        results: [WordResult(word: "CASA", emoji: "🏠", placed: "CASA", isCorrect: true, usedHint: true),
                                                  WordResult(word: "SOL", emoji: "☀️", placed: "S_L", isCorrect: false, usedHint: false)])
                context.insert(s)
                s.patient = p
            }
        }
        try context.save()
    }

    func counts(_ c: ModelContext) throws -> [Int] {
        [try c.fetchCount(FetchDescriptor<Patient>()), try c.fetchCount(FetchDescriptor<ExerciseSession>()), try c.fetchCount(FetchDescriptor<Word>())]
    }

    func testRoundTrip() throws {
        let source = try makeContainer(), target = try makeContainer()
        try populate(source.mainContext)
        let data = try BackupService.export(from: source.mainContext)
        try BackupService.importReplacingAll(data, into: target.mainContext)
        let ctx = target.mainContext
        XCTAssertEqual(try counts(ctx), [2, 3, 2])
        XCTAssertEqual(AppSettings.current(in: ctx).wordsPerSession, 7)
        XCTAssertTrue(AppSettings.current(in: ctx).didSeedWords)
        let lucia = try XCTUnwrap(try ctx.fetch(FetchDescriptor<Patient>()).first { $0.firstName == "Lucía" })
        XCTAssertEqual(lucia.sessions.count, 2)
        XCTAssertEqual(lucia.sessions.first?.results.map(\.placed).sorted(), ["CASA", "S_L"])
        XCTAssertEqual(Set(lucia.sessions.map(\.date)), [Date(timeIntervalSince1970: 1_800_000_000), Date(timeIntervalSince1970: 1_800_086_400)])
    }

    func testImportReplacesNotMerges() throws {
        let source = try makeContainer(), target = try makeContainer()
        try populate(source.mainContext)
        let data = try BackupService.export(from: source.mainContext)
        try populate(target.mainContext)
        target.mainContext.insert(Patient(firstName: "Extra", lastName: "X", age: 5, displayName: "Extra"))
        try target.mainContext.save()
        try BackupService.importReplacingAll(data, into: target.mainContext)
        XCTAssertEqual(try counts(target.mainContext), [2, 3, 2])
        XCTAssertEqual(try target.mainContext.fetchCount(FetchDescriptor<AppSettings>()), 1)
    }

    func testCorruptFileLeavesDataUntouched() throws {
        let c = try makeContainer()
        try populate(c.mainContext)
        let data = try BackupService.export(from: c.mainContext)
        XCTAssertThrowsError(try BackupService.importReplacingAll(data.prefix(data.count / 2), into: c.mainContext)) {
            XCTAssertEqual($0 as? BackupError, .invalidFile)
        }
        XCTAssertThrowsError(try BackupService.importReplacingAll(Data("{\"hola\":1}".utf8), into: c.mainContext)) {
            XCTAssertEqual($0 as? BackupError, .invalidFile)
        }
        XCTAssertEqual(try counts(c.mainContext), [2, 3, 2])
    }

    func testInvalidContentLeavesDataUntouched() throws {
        let c = try makeContainer()
        try populate(c.mainContext)
        var file = try JSONDecoder.backup.decode(BackupFile.self, from: BackupService.export(from: c.mainContext))
        file.wordsPerSession = 0
        XCTAssertThrowsError(try BackupService.importReplacingAll(JSONEncoder.backup.encode(file), into: c.mainContext))
        XCTAssertEqual(try counts(c.mainContext), [2, 3, 2])
    }

    func testNewerVersionRejected() throws {
        let c = try makeContainer()
        try populate(c.mainContext)
        var file = try JSONDecoder.backup.decode(BackupFile.self, from: BackupService.export(from: c.mainContext))
        file.formatVersion = BackupFile.currentVersion + 1
        XCTAssertThrowsError(try BackupService.importReplacingAll(JSONEncoder.backup.encode(file), into: c.mainContext)) {
            XCTAssertEqual($0 as? BackupError, .unsupportedVersion)
        }
        XCTAssertEqual(try counts(c.mainContext), [2, 3, 2])
    }

    func testExportHasNoPIN() throws {
        let c = try makeContainer()
        try populate(c.mainContext)
        let json = String(decoding: try BackupService.export(from: c.mainContext), as: UTF8.self).lowercased()
        XCTAssertFalse(json.contains("\"pin"))
    }

    func testFileName() {
        var comps = DateComponents(); comps.year = 2026; comps.month = 11; comps.day = 28; comps.hour = 10
        let date = Calendar(identifier: .gregorian).date(from: comps)!
        XCTAssertEqual(BackupService.fileName(for: date), "LectoBase-copia-2026-11-28.json")
    }

    func testErrorMessagesAreSpanish() {
        XCTAssertEqual(BackupError.invalidFile.message, "El archivo no es una copia válida de LectoBase.")
    }

    func testRoundTripV2() throws {
        let source = try makeContainer(), target = try makeContainer()
        let ctx = source.mainContext
        try populate(ctx)
        AppSettings.current(in: ctx).sentencesPerSession = 6
        ctx.insert(Sentence(text: "el sol sale.", emojis: "☀️", level: 1))
        ctx.insert(Sentence(text: "¿dónde está el gato?", emojis: "🐱❓", level: 2))
        let lucia = try XCTUnwrap(try ctx.fetch(FetchDescriptor<Patient>()).first { $0.firstName == "Lucía" })
        lucia.sentenceLevel = 3
        lucia.sentencePunctuation = true
        let s = ExerciseSession(date: Date(timeIntervalSince1970: 1_900_000_000), skill: .ordenarPalabras, total: 1, correct: 1,
                                correctWithoutHint: 1, results: [], level: 3, punctuation: true)
        ctx.insert(s)
        s.patient = lucia
        try ctx.save()

        try BackupService.importReplacingAll(try BackupService.export(from: ctx), into: target.mainContext)
        let t = target.mainContext
        XCTAssertEqual(AppSettings.current(in: t).sentencesPerSession, 6)
        XCTAssertTrue(AppSettings.current(in: t).didSeedSentences)
        let sentences = try t.fetch(FetchDescriptor<Sentence>(sortBy: [SortDescriptor(\.level)]))
        XCTAssertEqual(sentences.map(\.text), ["el sol sale.", "¿dónde está el gato?"])
        XCTAssertEqual(sentences.map(\.emojis), ["☀️", "🐱❓"])
        let imported = try XCTUnwrap(try t.fetch(FetchDescriptor<Patient>()).first { $0.firstName == "Lucía" })
        XCTAssertEqual(imported.sentenceLevel, 3)
        XCTAssertTrue(imported.sentencePunctuation)
        let sentenceSession = try XCTUnwrap(imported.sessions.first { $0.skill == .ordenarPalabras })
        XCTAssertEqual(sentenceSession.level, 3)
        XCTAssertEqual(sentenceSession.punctuation, true)
        XCTAssertTrue(imported.sessions.filter { $0.skill == .ordenaLetras }.allSatisfy { $0.level == nil })
    }

    func testImportsV1File() throws {
        let json = """
        {"app":"LectoBase","formatVersion":1,"exportedAt":"2026-11-28T10:00:00Z","wordsPerSession":8,
         "words":[{"id":"6F1C0E8A-1111-4C8B-9C7A-000000000001","text":"SOL","emoji":"☀️","createdAt":"2026-11-28T10:00:00Z"}],
         "patients":[{"id":"6F1C0E8A-1111-4C8B-9C7A-000000000002","firstName":"Lucía","lastName":"Pérez","age":7,
           "displayName":"Lucía","createdAt":"2026-11-28T10:00:00Z",
           "sessions":[{"id":"6F1C0E8A-1111-4C8B-9C7A-000000000003","date":"2026-11-28T10:05:00Z","skill":"ordenaLetras",
             "total":1,"correct":1,"correctWithoutHint":1,
             "results":[{"word":"SOL","emoji":"☀️","placed":"SOL","isCorrect":true,"usedHint":false}]}]}]}
        """
        let c = try makeContainer()
        try BackupService.importReplacingAll(Data(json.utf8), into: c.mainContext)
        let ctx = c.mainContext
        let patient = try XCTUnwrap(try ctx.fetch(FetchDescriptor<Patient>()).first)
        XCTAssertEqual(patient.sentenceLevel, 1)
        XCTAssertFalse(patient.sentencePunctuation)
        XCTAssertEqual(patient.sessions.count, 1)
        XCTAssertNil(patient.sessions.first?.level)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Sentence>()), StarterSentences.all.count)
        XCTAssertEqual(AppSettings.current(in: ctx).sentencesPerSession, 10)
        XCTAssertEqual(AppSettings.current(in: ctx).wordsPerSession, 8)
        XCTAssertTrue(AppSettings.current(in: ctx).didSeedSentences)
    }

    func testNewerVersionWithUnknownShape() throws {
        let c = try makeContainer()
        XCTAssertThrowsError(try BackupService.importReplacingAll(Data(#"{"app":"LectoBase","formatVersion":3,"patients":"x"}"#.utf8),
                                                                  into: c.mainContext)) {
            XCTAssertEqual($0 as? BackupError, .unsupportedVersion)
        }
    }

    func testRejectsBadSentenceLevel() throws {
        let c = try makeContainer()
        try populate(c.mainContext)
        c.mainContext.insert(Sentence(text: "el sol sale.", emojis: "☀️", level: 1))
        try c.mainContext.save()
        var file = try JSONDecoder.backup.decode(BackupFile.self, from: BackupService.export(from: c.mainContext))
        file.sentences?[0].level = 9
        XCTAssertThrowsError(try BackupService.importReplacingAll(JSONEncoder.backup.encode(file), into: c.mainContext)) {
            XCTAssertEqual($0 as? BackupError, .invalidFile)
        }
        file.sentences?[0].level = 1
        file.patients[0].sentenceLevel = 0
        XCTAssertThrowsError(try BackupService.importReplacingAll(JSONEncoder.backup.encode(file), into: c.mainContext)) {
            XCTAssertEqual($0 as? BackupError, .invalidFile)
        }
    }
}
