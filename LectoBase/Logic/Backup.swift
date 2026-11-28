import Foundation
import SwiftData

/// The on-disk backup format. Versioned so later app versions can read old copies.
/// The PIN is never part of it.
struct BackupFile: Codable {
    static let currentVersion = 1
    static let appIdentifier = "LectoBase"

    var app: String = BackupFile.appIdentifier
    var formatVersion: Int
    var exportedAt: Date
    var wordsPerSession: Int
    var words: [WordDTO]
    var patients: [PatientDTO]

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
    }

    struct SessionDTO: Codable {
        var id: UUID
        var date: Date
        var skill: String
        var total: Int
        var correct: Int
        var correctWithoutHint: Int
        var results: [WordResult]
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
        let file = BackupFile(
            formatVersion: BackupFile.currentVersion,
            exportedAt: .now,
            wordsPerSession: AppSettings.current(in: context).wordsPerSession,
            words: words.map { .init(id: $0.id, text: $0.text, emoji: $0.emoji, createdAt: $0.createdAt) },
            patients: patients.map { p in
                .init(id: p.id, firstName: p.firstName, lastName: p.lastName, age: p.age,
                      displayName: p.displayName, createdAt: p.createdAt,
                      sessions: p.sessions.sorted { $0.date < $1.date }.map { s in
                          .init(id: s.id, date: s.date, skill: s.skillRaw, total: s.total, correct: s.correct,
                                correctWithoutHint: s.correctWithoutHint, results: s.results)
                      })
            })
        return try JSONEncoder.backup.encode(file)
    }

    /// Replaces all patients, sessions, words and settings with the backup's.
    /// The file is fully decoded and validated before anything is deleted.
    @MainActor
    static func importReplacingAll(_ data: Data, into context: ModelContext) throws {
        let file = try decodeAndValidate(data)

        // Deleted object by object (not batch deletes) so nothing reaches the store
        // until the single save below, and a failure can be rolled back.
        for patient in try context.fetch(FetchDescriptor<Patient>()) { context.delete(patient) }
        for session in try context.fetch(FetchDescriptor<ExerciseSession>()) { context.delete(session) }
        for word in try context.fetch(FetchDescriptor<Word>()) { context.delete(word) }

        for w in file.words {
            context.insert(Word(id: w.id, text: w.text, emoji: w.emoji, createdAt: w.createdAt))
        }
        for p in file.patients {
            let patient = Patient(id: p.id, firstName: p.firstName, lastName: p.lastName, age: p.age,
                                  displayName: p.displayName, createdAt: p.createdAt)
            context.insert(patient)
            for s in p.sessions {
                let session = ExerciseSession(id: s.id, date: s.date, skill: Skill(rawValue: s.skill) ?? .ordenaLetras,
                                              total: s.total, correct: s.correct,
                                              correctWithoutHint: s.correctWithoutHint, results: s.results)
                context.insert(session)
                session.patient = patient
            }
        }
        let settings = AppSettings.current(in: context)
        settings.wordsPerSession = file.wordsPerSession
        settings.didSeedWords = true
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    static func decodeAndValidate(_ data: Data) throws -> BackupFile {
        let file: BackupFile
        do {
            file = try JSONDecoder.backup.decode(BackupFile.self, from: data)
        } catch {
            throw BackupError.invalidFile
        }
        guard file.app == BackupFile.appIdentifier else { throw BackupError.invalidFile }
        guard file.formatVersion <= BackupFile.currentVersion else { throw BackupError.unsupportedVersion }
        let valid = (1...50).contains(file.wordsPerSession)
            && file.words.allSatisfy { !$0.text.isEmpty && !$0.emoji.isEmpty }
            && file.patients.allSatisfy { p in
                !p.firstName.isEmpty && !p.displayName.isEmpty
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
