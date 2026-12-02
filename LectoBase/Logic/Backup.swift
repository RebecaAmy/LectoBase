import Foundation
import SwiftData

/// The on-disk backup format. Versioned so later app versions can read old copies.
/// The PIN is never part of it. Fields added in version 2 are optional so version 1
/// files still decode.
struct BackupFile: Codable {
    static let currentVersion = 2
    static let appIdentifier = "LectoBase"

    var app: String = BackupFile.appIdentifier
    var formatVersion: Int
    var exportedAt: Date
    var wordsPerSession: Int
    var words: [WordDTO]
    var patients: [PatientDTO]
    /// Version 2+.
    var sentencesPerSession: Int?
    /// Version 2+. Nil in a version 1 file, which then gets the starter sentences.
    var sentences: [SentenceDTO]?

    struct SentenceDTO: Codable {
        var id: UUID
        var text: String
        var emojis: String
        var level: Int
        var createdAt: Date
    }

    struct WordDTO: Codable {
        var id: UUID
        var text: String
        var emoji: String
        var createdAt: Date
    }

    struct PatientDTO: Codable {
        var id: UUID
        var firstName: String
        var lastName: String
        var age: Int
        var displayName: String
        var createdAt: Date
        var sessions: [SessionDTO]
        var sentenceLevel: Int?
        var sentencePunctuation: Bool?
    }

    struct SessionDTO: Codable {
        var id: UUID
        var date: Date
        var skill: String
        var total: Int
        var correct: Int
        var correctWithoutHint: Int
        var results: [WordResult]
        var level: Int?
        var punctuation: Bool?
    }

    /// Read first, so a newer file is recognised even when the rest doesn't decode.
    struct Header: Decodable {
        var app: String?
        var formatVersion: Int?
    }
}

enum BackupError: Error, Equatable {
    case invalidFile, unsupportedVersion

    var message: String {
        switch self {
        case .invalidFile: "El archivo no es una copia válida de LectoBase."
        case .unsupportedVersion: "Esta copia se hizo con una versión más nueva de LectoBase. Actualiza la app."
        }
    }
}

extension JSONEncoder {
    static var backup: JSONEncoder {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }
}

extension JSONDecoder {
    static var backup: JSONDecoder {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }
}

enum BackupService {
    @MainActor
    static func export(from context: ModelContext) throws -> Data {
        let words = try context.fetch(FetchDescriptor<Word>(sortBy: [SortDescriptor(\.text)]))
        let patients = try context.fetch(FetchDescriptor<Patient>(sortBy: [SortDescriptor(\.createdAt)]))
        let sentences = try context.fetch(FetchDescriptor<Sentence>(sortBy: [SortDescriptor(\.level), SortDescriptor(\.createdAt)]))
        let settings = AppSettings.current(in: context)
        let file = BackupFile(
            formatVersion: BackupFile.currentVersion,
            exportedAt: .now,
            wordsPerSession: settings.wordsPerSession,
            words: words.map { .init(id: $0.id, text: $0.text, emoji: $0.emoji, createdAt: $0.createdAt) },
            patients: patients.map { p in
                .init(id: p.id, firstName: p.firstName, lastName: p.lastName, age: p.age,
                      displayName: p.displayName, createdAt: p.createdAt,
                      sessions: p.sessions.sorted { $0.date < $1.date }.map { s in
                          .init(id: s.id, date: s.date, skill: s.skillRaw, total: s.total, correct: s.correct,
                                correctWithoutHint: s.correctWithoutHint, results: s.results,
                                level: s.level, punctuation: s.punctuation)
                      },
                      sentenceLevel: p.sentenceLevel, sentencePunctuation: p.sentencePunctuation)
            },
            sentencesPerSession: settings.sentencesPerSession,
            sentences: sentences.map { .init(id: $0.id, text: $0.text, emojis: $0.emojis, level: $0.level, createdAt: $0.createdAt) })
        return try JSONEncoder.backup.encode(file)
    }

    /// Replaces all patients, sessions, words, sentences and settings with the backup's.
    /// The file is fully decoded and validated before anything is deleted.
    @MainActor
    static func importReplacingAll(_ data: Data, into context: ModelContext) throws {
        let file = try decodeAndValidate(data)

        // Deleted object by object (not batch deletes) so nothing reaches the store
        // until the single save below, and a failure can be rolled back.
        for patient in try context.fetch(FetchDescriptor<Patient>()) { context.delete(patient) }
        for session in try context.fetch(FetchDescriptor<ExerciseSession>()) { context.delete(session) }
        for word in try context.fetch(FetchDescriptor<Word>()) { context.delete(word) }
        for sentence in try context.fetch(FetchDescriptor<Sentence>()) { context.delete(sentence) }

        for w in file.words {
            context.insert(Word(id: w.id, text: w.text, emoji: w.emoji, createdAt: w.createdAt))
        }
        if let sentences = file.sentences {
            for s in sentences {
                context.insert(Sentence(id: s.id, text: s.text, emojis: s.emojis, level: s.level, createdAt: s.createdAt))
            }
        } else {
            for entry in StarterSentences.all {
                context.insert(Sentence(text: entry.text, emojis: entry.emojis, level: entry.level))
            }
        }
        for p in file.patients {
            let patient = Patient(id: p.id, firstName: p.firstName, lastName: p.lastName, age: p.age,
                                  displayName: p.displayName, createdAt: p.createdAt)
            patient.sentenceLevel = p.sentenceLevel ?? 1
            patient.sentencePunctuation = p.sentencePunctuation ?? false
            context.insert(patient)
            for s in p.sessions {
                let session = ExerciseSession(id: s.id, date: s.date, skill: Skill(rawValue: s.skill) ?? .ordenaLetras,
                                              total: s.total, correct: s.correct,
                                              correctWithoutHint: s.correctWithoutHint, results: s.results,
                                              level: s.level, punctuation: s.punctuation)
                context.insert(session)
                session.patient = patient
            }
        }
        let settings = AppSettings.current(in: context)
        settings.wordsPerSession = file.wordsPerSession
        settings.didSeedWords = true
        settings.sentencesPerSession = file.sentencesPerSession ?? AppSettings.defaultSentencesPerSession
        settings.didSeedSentences = true
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    static func decodeAndValidate(_ data: Data) throws -> BackupFile {
        guard let header = try? JSONDecoder.backup.decode(BackupFile.Header.self, from: data),
              header.app == BackupFile.appIdentifier, let version = header.formatVersion
        else { throw BackupError.invalidFile }
        guard version <= BackupFile.currentVersion else { throw BackupError.unsupportedVersion }
        let file: BackupFile
        do {
            file = try JSONDecoder.backup.decode(BackupFile.self, from: data)
        } catch {
            throw BackupError.invalidFile
        }
        let levels = SentenceRules.levels
        let valid = (1...50).contains(file.wordsPerSession)
            && file.sentencesPerSession.map { (1...50).contains($0) } ?? true
            && (file.sentences ?? []).allSatisfy { !$0.text.isEmpty && !$0.emojis.isEmpty && levels.contains($0.level) }
            && file.words.allSatisfy { !$0.text.isEmpty && !$0.emoji.isEmpty }
            && file.patients.allSatisfy { p in
                !p.firstName.isEmpty && !p.displayName.isEmpty
                    && p.sentenceLevel.map(levels.contains) ?? true
                    && p.sessions.allSatisfy { $0.total >= 0 && $0.correct <= $0.total && $0.correctWithoutHint <= $0.correct }
            }
        guard valid else { throw BackupError.invalidFile }
        return file
    }

    /// e.g. `LectoBase-copia-2026-11-28.json`
    static func fileName(for date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "es_ES")
        f.dateFormat = "yyyy-MM-dd"
        return "LectoBase-copia-\(f.string(from: date)).json"
    }
}
