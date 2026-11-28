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
}
