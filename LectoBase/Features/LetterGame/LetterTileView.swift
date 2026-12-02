import SwiftUI

/// A letter tile. Looks the same wherever it is: no right/wrong signal.
struct LetterTileView: View {
    let letter: Character
    let size: CGFloat

    var body: some View {
        Text(String(letter))
            .font(.system(size: size * 0.58, weight: .bold, design: .rounded))
            .foregroundStyle(Color.primary)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.2)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.18), radius: 3, y: 2))
            .overlay(RoundedRectangle(cornerRadius: size * 0.2).strokeBorder(Color.orange, lineWidth: 3))
    }
}

/// An empty spot (a slot, or where a tile was in the pool).
struct EmptySpotView: View {
    let size: CGFloat
    var dashed = true

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.2)
            .strokeBorder(Color.secondary.opacity(dashed ? 0.6 : 0.2),
                          style: StrokeStyle(lineWidth: 3, dash: dashed ? [10, 6] : []))
            .frame(width: size, height: size)
    }
}
