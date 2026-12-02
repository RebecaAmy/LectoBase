import XCTest
@testable import LectoBase

final class SentenceRulesTests: XCTestCase {
    func testPieces() {
        XCTAssertEqual(SentenceRules.pieces(of: "¿el perro duerme?"), ["¿", "el", "perro", "duerme", "?"])
        XCTAssertEqual(SentenceRules.pieces(of: "el niño come, bebe."), ["el", "niño", "come", ",", "bebe", "."])
    }

    func testNormalize() {
        XCTAssertEqual(SentenceRules.normalize("  ¿ El  Perro duerme ? "), "¿el perro duerme?")
        XCTAssertEqual(SentenceRules.normalize("ÁRBOL ñu"), "árbol ñu")
    }

    func testJoin() {
        XCTAssertEqual(SentenceRules.join(["¡", "qué", "sol", "!"]), "¡qué sol!")
        XCTAssertEqual(SentenceRules.join(["el", "_", "come", "."]), "el _ come.")
        XCTAssertEqual(SentenceRules.join(["sí", ",", "no"]), "sí, no")
    }

    func validate(_ text: String, _ emojis: String = "👦", existing: [String] = []) -> Result<(text: String, emojis: String), SentenceValidationError> {
        SentenceRules.validate(text: text, emojis: emojis, existing: existing)
    }

    func error(_ r: Result<(text: String, emojis: String), SentenceValidationError>) -> SentenceValidationError? {
        if case .failure(let e) = r { return e }
        return nil
    }

    func testWordCount() {
        XCTAssertEqual(error(validate("sol")), .wordCount)
        XCTAssertEqual(error(validate(Array(repeating: "a", count: 13).joined(separator: " "))), .wordCount)
        XCTAssertEqual(error(validate("¿sí?")), .wordCount, "punctuation doesn't count as a word")
        XCTAssertNil(error(validate(Array(repeating: "a", count: 12).joined(separator: " "))))
    }

    func testInvalidCharacters() {
        XCTAssertEqual(error(validate("el niño 3")), .invalidCharacters)
        XCTAssertEqual(error(validate("el niño; come")), .invalidCharacters)
    }

    func testEmojis() {
        XCTAssertEqual(error(validate("el niño come", "")), .emojisMissing)
        XCTAssertEqual(error(validate("el niño come", "  ")), .emojisMissing)
        XCTAssertEqual(error(validate("el niño come", "👦a")), .emojisInvalid)
        XCTAssertEqual(error(validate("el niño come", "👦🥪🍞🐶🐱")), .emojisInvalid)
        guard case .success(let ok) = validate("el niño come", "👦 🥪") else { return XCTFail() }
        XCTAssertEqual(ok.emojis, "👦🥪")
        XCTAssertNil(error(validate("el sol sale.", "☀️⬆️")))
    }

    func testDuplicateAndNormalizedResult() {
        XCTAssertEqual(error(validate("El niño  come .", existing: ["el niño come."])), .duplicate)
        guard case .success(let ok) = validate("  El Niño come . ") else { return XCTFail() }
        XCTAssertEqual(ok.text, "el niño come.")
    }

    func testMessagesAreSpanish() {
        XCTAssertEqual(SentenceValidationError.wordCount.message, "La frase debe tener entre 2 y 12 palabras.")
        XCTAssertEqual(SentenceValidationError.invalidCharacters.message, "Usa solo letras, espacios y los signos ¿ ? ¡ ! . ,")
        XCTAssertEqual(SentenceValidationError.emojisMissing.message, "Elige al menos un emoji.")
        XCTAssertEqual(SentenceValidationError.emojisInvalid.message, "Usa de 1 a 4 emojis, sin otros caracteres.")
        XCTAssertEqual(SentenceValidationError.duplicate.message, "Esa frase ya está en la lista.")
    }

    func testSentenceItemWithAndWithoutPunctuation() {
        let entry = SentenceEntry(text: "¿el perro duerme?", emojis: "🐶😴", level: 2)
        let off = PuzzleItem.sentence(entry, punctuation: false)
        XCTAssertEqual(off.pieces, ["el", "perro", "duerme"])
        XCTAssertEqual(off.text, "el perro duerme")
        XCTAssertEqual(off.emoji, "🐶😴")
        let on = PuzzleItem.sentence(entry, punctuation: true)
        XCTAssertEqual(on.pieces.count, 5)
        XCTAssertEqual(on.text, "¿el perro duerme?")
    }

    func testPunctuationOffIsCorrectWithoutPunctuation() {
        let item = PuzzleItem.sentence(SentenceEntry(text: "el sol sale.", emojis: "☀️", level: 1), punctuation: false)
        var rng = SeededRNG(seed: 1)
        var p = OrderPuzzle(item: item, rng: &rng)
        XCTAssertFalse(p.tiles.contains { $0.text == "." })
        XCTAssertEqual(p.slots.count, 3)
        for (slot, word) in ["el", "sol", "sale"].enumerated() {
            p.place(tileID: p.poolTiles.first { $0.text == word }!.id, inSlot: slot)
        }
        XCTAssertTrue(p.isCorrect)
        XCTAssertEqual(p.placedText, "el sol sale")
    }
}
