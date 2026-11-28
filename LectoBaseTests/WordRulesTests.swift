import XCTest
@testable import LectoBase

final class WordRulesTests: XCTestCase {
    func error(_ text: String, _ emoji: String, existing: [String] = []) -> WordValidationError? {
        if case .failure(let e) = WordRules.validate(text: text, emoji: emoji, existing: existing) { return e }
        return nil
    }

    func testNormalizeDecomposedAccent() {
        let n = WordRules.normalize("cami\u{006F}\u{0301}n ")
        XCTAssertEqual(n, "CAMIÓN")
        XCTAssertEqual(n.count, 6)
        XCTAssertEqual(WordRules.normalize("niño"), "NIÑO")
    }

    func testValidateRejects() {
        XCTAssertEqual(error("A", "🏠"), .length)
        XCTAssertEqual(error("ABCDEFGHIJK", "🏠"), .length)
        XCTAssertEqual(error("CASA1", "🏠"), .invalidCharacters)
        XCTAssertEqual(error("HOLA MUNDO", "🏠"), .invalidCharacters)
        XCTAssertEqual(error("CASA", ""), .emojiMissing)
        XCTAssertEqual(error("CASA", "🏠🐱"), .emojiNotSingle)
        XCTAssertEqual(error("CASA", "a"), .emojiNotSingle)
        XCTAssertEqual(error("CASA", "1"), .emojiNotSingle)
        XCTAssertEqual(error("casa", "🏠", existing: ["CASA"]), .duplicate)
    }

    func testValidateAcceptsAndNormalizes() throws {
        let ok = try WordRules.validate(text: " camión", emoji: " 🚚 ", existing: ["CASA"]).get()
        XCTAssertEqual(ok.text, "CAMIÓN")
        XCTAssertEqual(ok.emoji, "🚚")
        XCTAssertNoThrow(try WordRules.validate(text: "FAMILIA", emoji: "👨‍👩‍👧", existing: []).get())
        XCTAssertNoThrow(try WordRules.validate(text: "SOL", emoji: "☀️", existing: []).get())
        XCTAssertNoThrow(try WordRules.validate(text: "PINGÜINO", emoji: "🐧", existing: []).get())
    }

    func testMessagesAreSpanish() {
        XCTAssertEqual(WordValidationError.length.message, "La palabra debe tener entre 2 y 10 letras.")
        XCTAssertEqual(WordValidationError.duplicate.message, "Esa palabra ya está en la lista.")
    }
}
