import Foundation
import SwiftData

@Model
final class AppSettings {
    static let defaultWordsPerSession = 10
    static let defaultSentencesPerSession = 10

    var wordsPerSession: Int = AppSettings.defaultWordsPerSession
    var didSeedWords: Bool = false
    var sentencesPerSession: Int = AppSettings.defaultSentencesPerSession
    var didSeedSentences: Bool = false

    init() {}

    /// The single settings row, created on first access.
    static func current(in context: ModelContext) -> AppSettings {
        if let existing = try? context.fetch(FetchDescriptor<AppSettings>()).first {
            return existing
        }
        let settings = AppSettings()
        context.insert(settings)
        return settings
    }

    static func exists(in context: ModelContext) -> Bool {
        ((try? context.fetchCount(FetchDescriptor<AppSettings>())) ?? 0) > 0
    }
}
