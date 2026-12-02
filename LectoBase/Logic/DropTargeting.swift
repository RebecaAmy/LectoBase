import CoreGraphics

enum DropTargeting {
    /// The slot a tile dropped at `point` lands in, if any.
    static func slot(at point: CGPoint, frames: [Int: CGRect], slotCount: Int) -> Int? {
        frames
            .filter { $0.key < slotCount }  // frames left over from a longer previous word
            .filter { $0.value.insetBy(dx: -16, dy: -24).contains(point) }
            .min { distance($0.value, point) < distance($1.value, point) }?.key
    }

    private static func distance(_ rect: CGRect, _ p: CGPoint) -> CGFloat {
        hypot(rect.midX - p.x, rect.midY - p.y)
    }
}
