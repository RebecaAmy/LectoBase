import SwiftUI

/// Lays subviews out left to right, wrapping onto new lines; each line is centred.
struct WrapLayout: Layout {
    var spacing: CGFloat = 14
    var lineSpacing: CGFloat = 14

    private func lines(_ sizes: [CGSize], maxWidth: CGFloat) -> [[Int]] {
        var result: [[Int]] = [[]]
        var x: CGFloat = 0
        for (i, size) in sizes.enumerated() {
            let needed = result[result.count - 1].isEmpty ? size.width : x + spacing + size.width
            if needed > maxWidth, !result[result.count - 1].isEmpty {
                result.append([i])
                x = size.width
            } else {
                result[result.count - 1].append(i)
                x = needed
            }
        }
        return result
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let maxWidth = proposal.width ?? .infinity
        let rows = lines(sizes, maxWidth: maxWidth)
        var width: CGFloat = 0, height: CGFloat = 0
        for (n, row) in rows.enumerated() {
            let w = row.map { sizes[$0].width }.reduce(0, +) + CGFloat(max(row.count - 1, 0)) * spacing
            width = max(width, w)
            height += (row.map { sizes[$0].height }.max() ?? 0) + (n > 0 ? lineSpacing : 0)
        }
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var y = bounds.minY
        for row in lines(sizes, maxWidth: bounds.width) {
            let rowWidth = row.map { sizes[$0].width }.reduce(0, +) + CGFloat(max(row.count - 1, 0)) * spacing
            let rowHeight = row.map { sizes[$0].height }.max() ?? 0
            var x = bounds.minX + (bounds.width - rowWidth) / 2
            for i in row {
                subviews[i].place(at: CGPoint(x: x, y: y + (rowHeight - sizes[i].height) / 2),
                                  anchor: .topLeading, proposal: ProposedViewSize(sizes[i]))
                x += sizes[i].width + spacing
            }
            y += rowHeight + lineSpacing
        }
    }
}
