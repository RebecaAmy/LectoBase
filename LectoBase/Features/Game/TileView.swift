import SwiftUI

/// A tile (a letter, a word or a punctuation mark). Looks the same wherever it is:
/// no right/wrong signal.
struct TileView: View {
    let text: String
    let width: CGFloat
    let height: CGFloat
    let fontSize: CGFloat

    var body: some View {
        Text(text)
            .font(.system(size: fontSize, weight: .bold, design: .rounded))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(Color.primary)
            .frame(width: width, height: height)
            .background(
                RoundedRectangle(cornerRadius: height * 0.2)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.18), radius: 3, y: 2))
            .overlay(RoundedRectangle(cornerRadius: height * 0.2).strokeBorder(Color.orange, lineWidth: 3))
    }
}

/// An empty spot (a slot, or where a tile was in the pool).
struct EmptySpotView: View {
    let width: CGFloat
    let height: CGFloat
    var dashed = true

    var body: some View {
        RoundedRectangle(cornerRadius: height * 0.2)
            .strokeBorder(Color.secondary.opacity(dashed ? 0.6 : 0.2),
                          style: StrokeStyle(lineWidth: 3, dash: dashed ? [10, 6] : []))
            .frame(width: width, height: height)
    }
}
