import Foundation
import SwiftData

enum Seeder {
    /// Inserts the starter words once per database. Driven by `didSeedWords`,
    /// never by "no words", so words the therapist deleted don't come back.
    static func seedIfNeeded(_ context: ModelContext) throws {
        let settings = AppSettings.current(in: context)
        guard !settings.didSeedWords else { return }
        for entry in StarterWords.all {
            context.insert(Word(text: entry.text, emoji: entry.emoji))
        }
        settings.didSeedWords = true
        try context.save()
    }
}
