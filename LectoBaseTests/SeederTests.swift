import XCTest
import SwiftData
@testable import LectoBase

@MainActor
final class SeederTests: XCTestCase {
    func testSeedOnlyOnce() throws {
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        try Seeder.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Word>()), StarterWords.all.count)
        try Seeder.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Word>()), StarterWords.all.count)
        try context.delete(model: Word.self)
        try context.save()
        try Seeder.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Word>()), 0, "deleted starter words must not come back")
    }

    func testSeedsStarterSentencesOnce() throws {
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        try Seeder.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Sentence>()), StarterSentences.all.count)
        XCTAssertTrue(AppSettings.current(in: context).didSeedSentences)
        try Seeder.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Sentence>()), StarterSentences.all.count)
        for s in try context.fetch(FetchDescriptor<Sentence>()) { context.delete(s) }
        try context.save()
        try Seeder.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Sentence>()), 0, "deleted sentences must not come back")
    }

    func testV1DatabaseGetsSentencesAndKeepsWords() throws {
        let container = try ModelContainerFactory.make(inMemory: true)
        let context = container.mainContext
        AppSettings.current(in: context).didSeedWords = true
        for t in ["SOL", "PAN", "OSO"] { context.insert(Word(text: t, emoji: "☀️")) }
        try context.save()
        try Seeder.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Word>()), 3)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Sentence>()), StarterSentences.all.count)
    }
}
