import Foundation
import SwiftData

enum Seeder {
    /// Inserts the starter words and sentences once per database. Driven by the
    /// `didSeed…` flags, never by "the list is empty", so items the therapist
    /// deleted don't come back. The flags are separate so a v1 database gets the
    /// starter sentences without touching its words.
    static func seedIfNeeded(_ context: ModelContext) throws {
        let settings = AppSettings.current(in: context)
        guard !settings.didSeedWords || !settings.didSeedSentences else { return }
        if !settings.didSeedWords {
            for entry in StarterWords.all {
                context.insert(Word(text: entry.text, emoji: entry.emoji))
            }
            settings.didSeedWords = true
        }
        if !settings.didSeedSentences {
            for entry in StarterSentences.all {
                context.insert(Sentence(text: entry.text, emojis: entry.emojis, level: entry.level))
            }
            settings.didSeedSentences = true
        }
        try context.save()
    }
}
