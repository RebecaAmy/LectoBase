import Foundation

struct SentenceEntry: Hashable, Sendable {
    let text: String
    let emojis: String
    let level: Int
}

enum SentenceValidationError: Error, Equatable {
    case wordCount, invalidCharacters, emojisMissing, emojisInvalid, duplicate

    var message: String {
        switch self {
        case .wordCount: "La frase debe tener entre 2 y 12 palabras."
        case .invalidCharacters: "Usa solo letras, espacios y los signos ¿ ? ¡ ! . ,"
        case .emojisMissing: "Elige al menos un emoji."
        case .emojisInvalid: "Usa de 1 a 4 emojis, sin otros caracteres."
        case .duplicate: "Esa frase ya está en la lista."
        }
    }
}

enum SentenceRules {
    static let punctuation: Set<String> = ["¿", "?", "¡", "!", ".", ","]
    static let wordRange = 2...12
    static let emojiRange = 1...4
    static let levels = 1...5
    static let allowedLetters: Set<Character> = Set("abcdefghijklmnopqrstuvwxyzñáéíóúü")
    private static let opening: Set<String> = ["¿", "¡"]
    private static let spanish = Locale(identifier: "es_ES")

    /// Words and punctuation marks, in order. Each punctuation mark is its own piece.
    static func pieces(of text: String) -> [String] {
        var result: [String] = []
        var word = ""
        func flush() {
            if !word.isEmpty { result.append(word); word = "" }
        }
        for c in text {
            if c.isWhitespace {
                flush()
            } else if punctuation.contains(String(c)) {
                flush()
                result.append(String(c))
            } else {
                word.append(c)
            }
        }
        flush()
        return result
    }

    /// Joins pieces as written Spanish: no space after ¿ ¡, none before ? ! . ,
    static func join(_ pieces: [String]) -> String {
        var out = ""
        var previous: String?
        for piece in pieces {
            let attaches = previous.map { opening.contains($0) } ?? true
            let closing = punctuation.contains(piece) && !opening.contains(piece)
            if !attaches && !closing { out += " " }
            out += piece
            previous = piece
        }
        return out
    }

    /// Lowercase, NFC, single spaces and standard punctuation spacing.
    static func normalize(_ text: String) -> String {
        let lower = text.precomposedStringWithCanonicalMapping.lowercased(with: spanish).precomposedStringWithCanonicalMapping
        return join(pieces(of: lower))
    }

    static func normalizeEmojis(_ s: String) -> String {
        String(s.filter { !$0.isWhitespace })
    }

    /// `existing` holds the other sentences' texts (exclude the one being edited).
    static func validate(text: String, emojis: String, existing: [String])
        -> Result<(text: String, emojis: String), SentenceValidationError> {
        let sentence = normalize(text)
        let all = pieces(of: sentence)
        let words = all.filter { !punctuation.contains($0) }
        guard words.allSatisfy({ $0.allSatisfy(allowedLetters.contains) }) else { return .failure(.invalidCharacters) }
        guard wordRange.contains(words.count) else { return .failure(.wordCount) }
        let icons = normalizeEmojis(emojis)
        guard !icons.isEmpty else { return .failure(.emojisMissing) }
        guard emojiRange.contains(icons.count), icons.allSatisfy({ WordRules.isSingleEmoji(String($0)) })
        else { return .failure(.emojisInvalid) }
        guard !existing.map(normalize).contains(sentence) else { return .failure(.duplicate) }
        return .success((sentence, icons))
    }
}

extension PuzzleItem {
    /// A sentence as pieces; punctuation marks are left out when the patient plays without them.
    static func sentence(_ entry: SentenceEntry, punctuation: Bool) -> PuzzleItem {
        let all = SentenceRules.pieces(of: entry.text)
        let pieces = punctuation ? all : all.filter { !SentenceRules.punctuation.contains($0) }
        return PuzzleItem(kind: .sentence, pieces: pieces, emoji: entry.emojis)
    }
}
