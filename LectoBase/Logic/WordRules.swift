import Foundation

enum WordValidationError: Error, Equatable {
    case length, invalidCharacters, emojiMissing, emojiNotSingle, duplicate

    var message: String {
        switch self {
        case .length: "La palabra debe tener entre 2 y 10 letras."
        case .invalidCharacters: "Solo se permiten letras."
        case .emojiMissing: "Elige un emoji."
        case .emojiNotSingle: "Usa un solo emoji."
        case .duplicate: "Esa palabra ya está en la lista."
        }
    }
}

enum WordRules {
    static let lengthRange = 2...10
    static let allowedLetters: Set<Character> = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZÑÁÉÍÓÚÜ")
    private static let spanish = Locale(identifier: "es_ES")

    /// Trimmed, NFC-composed, uppercase (so "camión" from any keyboard is "CAMIÓN").
    static func normalize(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .precomposedStringWithCanonicalMapping
            .uppercased(with: spanish)
            .precomposedStringWithCanonicalMapping
    }

    static func isSingleEmoji(_ text: String) -> Bool {
        guard text.count == 1, let first = text.unicodeScalars.first else { return false }
        return first.properties.isEmoji && (first.properties.isEmojiPresentation || text.unicodeScalars.count > 1)
    }

    /// `existing` holds the other words in the list (exclude the word being edited).
    static func validate(text: String, emoji: String, existing: [String]) -> Result<(text: String, emoji: String), WordValidationError> {
        let word = normalize(text)
        let icon = emoji.trimmingCharacters(in: .whitespacesAndNewlines)
        guard lengthRange.contains(word.count) else { return .failure(.length) }
        guard word.allSatisfy(allowedLetters.contains) else { return .failure(.invalidCharacters) }
        guard !icon.isEmpty else { return .failure(.emojiMissing) }
        guard isSingleEmoji(icon) else { return .failure(.emojiNotSingle) }
        guard !existing.map(normalize).contains(word) else { return .failure(.duplicate) }
        return .success((word, icon))
    }
}
