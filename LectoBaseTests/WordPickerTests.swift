import XCTest
@testable import LectoBase

final class WordPickerTests: XCTestCase {
    let forty = (0..<40).map { WordEntry(text: "W\($0)", emoji: "🏠") }

    func testPickNoRepeats() {
        var rng = SeededRNG(seed: 3)
        let picked = WordPicker.pick(from: forty, count: 10, rng: &rng)
        XCTAssertEqual(picked.count, 10)
        XCTAssertEqual(Set(picked).count, 10)
    }

    func testPickFewerThanCount() {
        var rng = SeededRNG(seed: 3)
        XCTAssertEqual(Set(WordPicker.pick(from: Array(forty.prefix(3)), count: 10, rng: &rng)), Set(forty.prefix(3)))
    }

    func testPickEmpty() {
        var rng = SeededRNG(seed: 3)
        XCTAssertEqual(WordPicker.pick(from: [], count: 10, rng: &rng), [])
    }

    func testStarterWordsAreValid() throws {
        let all = StarterWords.all
        XCTAssertTrue((35...45).contains(all.count), "count \(all.count)")
        for (i, w) in all.enumerated() {
            let others = all.enumerated().filter { $0.offset != i }.map(\.element.text)
            let ok = try WordRules.validate(text: w.text, emoji: w.emoji, existing: others).get()
            XCTAssertEqual(ok.text, w.text, "starter word must already be normalized")
            XCTAssertTrue((3...7).contains(w.text.count), w.text)
        }
    }
}
