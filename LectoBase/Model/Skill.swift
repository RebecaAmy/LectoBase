import Foundation

/// The language skills offered to a patient. `allCases` order is the card order.
enum Skill: String, CaseIterable, Codable, Identifiable, Sendable {
    case ordenaLetras
    case ordenarPalabras
    case concienciaFonologica
    case concienciaSilabica

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ordenaLetras: "Ordena las letras"
        case .ordenarPalabras: "Ordenar las palabras"
        case .concienciaFonologica: "Conciencia fonológica"
        case .concienciaSilabica: "Conciencia silábica"
        }
    }

    var isAvailable: Bool { self == .ordenaLetras || self == .ordenarPalabras }

    var symbolName: String {
        switch self {
        case .ordenaLetras: "textformat.abc"
        case .ordenarPalabras: "text.word.spacing"
        case .concienciaFonologica: "ear"
        case .concienciaSilabica: "hand.tap"
        }
    }
}
