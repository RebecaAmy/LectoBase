import Foundation
import SwiftData

enum ModelContainerFactory {
    static let schema = Schema([Patient.self, Word.self, ExerciseSession.self, AppSettings.self, Sentence.self])

    /// The app always uses `inMemory: false` and the default location; tests use `true` or a file `url`.
    static func make(inMemory: Bool = false, url: URL? = nil) throws -> ModelContainer {
        let configuration = if let url {
            ModelConfiguration(schema: schema, url: url)
        } else {
            ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        }
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
