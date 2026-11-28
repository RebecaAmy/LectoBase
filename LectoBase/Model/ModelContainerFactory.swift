import Foundation
import SwiftData

enum ModelContainerFactory {
    static let schema = Schema([Patient.self, Word.self, ExerciseSession.self, AppSettings.self])

    /// The app always uses `inMemory: false`; tests use `true`.
    static func make(inMemory: Bool = false) throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
