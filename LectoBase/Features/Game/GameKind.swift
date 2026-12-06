import SwiftUI
import UIKit

/// What differs between the ordering games: labels and tile sizes.
enum GameKind {
    case letters, sentences

    var skill: Skill {
        switch self {
        case .letters: .ordenaLetras
        case .sentences: .ordenarPalabras
        }
    }

    var progressLabel: String {
        switch self {
        case .letters: "Palabra"
        case .sentences: "Frase"
        }
    }

    var hintedTitle: String {
        switch self {
        case .letters: "Palabras con pista:"
        case .sentences: "Frases con pista:"
        }
    }
}

/// Sizes for one puzzle on screen.
struct TileMetrics {
    let fontSize: CGFloat
    let height: CGFloat
    /// Every slot has this width, so slot sizes give no hint.
    let slotWidth: CGFloat
    /// Width of each tile, by tile id.
    let tileWidths: [CGFloat]

    static let spacing: CGFloat = 14
    static let sidePadding: CGFloat = 64

    static func make(kind: GameKind, puzzle: OrderPuzzle, width: CGFloat) -> TileMetrics {
        let available = max(width - sidePadding, 100)
        let count = puzzle.slots.count
        switch kind {
        case .letters:
            let size = max(44, min(110, (available - CGFloat(max(count - 1, 0)) * spacing) / CGFloat(max(count, 1))))
            return TileMetrics(fontSize: size * 0.58, height: size, slotWidth: size,
                               tileWidths: Array(repeating: size, count: puzzle.tiles.count))
        case .sentences:
            // Largest font from 44 down to 28 that keeps the slots on at most two lines.
            var chosen: TileMetrics?
            for font in stride(from: CGFloat(44), through: 28, by: -2) {
                let m = sentence(puzzle: puzzle, fontSize: font, available: available)
                let perLine = max(1, Int((available + spacing) / (m.slotWidth + spacing)))
                chosen = m
                if m.slotWidth <= available && (count + perLine - 1) / perLine <= 2 { break }
            }
            return chosen!
        }
    }

    private static func sentence(puzzle: OrderPuzzle, fontSize: CGFloat, available: CGFloat) -> TileMetrics {
        let font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        let rounded = font.fontDescriptor.withDesign(.rounded).map { UIFont(descriptor: $0, size: fontSize) } ?? font
        let padding = fontSize * 0.9
        let widths = puzzle.tiles.map { tile in
            max(fontSize * 1.4, ceil((tile.text as NSString).size(withAttributes: [.font: rounded]).width) + padding)
        }
        let slot = min(widths.max() ?? fontSize, available)
        return TileMetrics(fontSize: fontSize, height: ceil(fontSize * 1.7), slotWidth: slot, tileWidths: widths)
    }
}
