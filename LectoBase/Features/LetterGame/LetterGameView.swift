import SwiftUI
import SwiftData

/// *Ordena las letras*: drag the scrambled letters into the slots.
/// Deliberately gives no feedback on whether letters are right.
struct LetterGameView: View {
    let patient: Patient

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var round: LetterGameRound
    @State private var summary: SessionSummary?
    @State private var showHint = false
    @State private var confirmExit = false
    @State private var saveFailed = false

    @State private var slotFrames: [Int: CGRect] = [:]
    @State private var drag: (tileID: Int, translation: CGSize)?

    private let space = "letterGame"

    init(patient: Patient, round: LetterGameRound) {
        self.patient = patient
        _round = State(initialValue: round)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let summary {
                    LetterGameSummaryView(summary: summary) { dismiss() }
                } else {
                    game
                }
            }
            .toolbar {
                if summary == nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Salir") { confirmExit = true }
                    }
                    ToolbarItem(placement: .principal) {
                        Text("Palabra \(round.currentIndex + 1) de \(round.count)")
                            .font(.title2.bold())
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        // An alert, not a confirmation dialog: on iPad a dialog becomes a popover
        // and hides the "Seguir jugando" button.
        .alert("¿Salir del ejercicio? No se guardará.", isPresented: $confirmExit) {
            Button("Salir", role: .destructive) { dismiss() }
            Button("Seguir jugando", role: .cancel) {}
        }
        .sheet(isPresented: $showHint) { HintView(emoji: round.current.emoji) }
        .alert("No se pudo guardar el ejercicio.", isPresented: $saveFailed) {
            Button("Aceptar", role: .cancel) {}
        }
    }

    // MARK: Game

    private var game: some View {
        GeometryReader { geo in
            let puzzle = round.current
            let size = tileSize(for: puzzle.slots.count, width: geo.size.width)
            VStack(spacing: 0) {
                Spacer()
                slotsRow(puzzle, size: size)
                    .zIndex(dragIsFromSlot ? 1 : 0)
                Spacer()
                poolRow(puzzle, size: size)
                    .zIndex(dragIsFromSlot ? 0 : 1)
                Spacer()
                buttons
                    .padding(.bottom, 32)
            }
            .frame(maxWidth: .infinity)
            .coordinateSpace(name: space)
            .id(round.currentIndex)
        }
    }

    private var dragIsFromSlot: Bool {
        guard let id = drag?.tileID else { return false }
        return round.current.slots.contains(id)
    }

    private func tileSize(for count: Int, width: CGFloat) -> CGFloat {
        let spacing: CGFloat = 14
        let available = width - 64 - CGFloat(max(count - 1, 0)) * spacing
        return max(44, min(110, available / CGFloat(max(count, 1))))
    }

    private func slotsRow(_ puzzle: LetterPuzzle, size: CGFloat) -> some View {
        HStack(spacing: 14) {
            ForEach(puzzle.slots.indices, id: \.self) { slot in
                ZStack {
                    EmptySpotView(size: size)
                    if let tile = puzzle.tile(inSlot: slot) {
                        draggableTile(tile, size: size)
                    }
                }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(space)) } action: { slotFrames[slot] = $0 }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("slot-\(slot)")
            }
        }
    }

    /// The pool keeps every tile's original spot, so letters don't jump around.
    private func poolRow(_ puzzle: LetterPuzzle, size: CGFloat) -> some View {
        let inPool = Set(puzzle.poolTiles.map(\.id))
        return HStack(spacing: 14) {
            ForEach(puzzle.tiles) { tile in
                ZStack {
                    EmptySpotView(size: size, dashed: false)
                    if inPool.contains(tile.id) {
                        draggableTile(tile, size: size)
                    }
                }
            }
        }
    }

    private func draggableTile(_ tile: LetterTile, size: CGFloat) -> some View {
        let isDragged = drag?.tileID == tile.id
        return LetterTileView(letter: tile.letter, size: size)
            .scaleEffect(isDragged ? 1.1 : 1)
            .offset(isDragged ? drag!.translation : .zero)
            .zIndex(isDragged ? 1 : 0)
            .gesture(
                // Starts immediately (no long press), which is easier for young children.
                DragGesture(minimumDistance: 0, coordinateSpace: .named(space))
                    .onChanged { value in drag = (tile.id, value.translation) }
                    .onEnded { value in drop(tileID: tile.id, at: value.location, moved: value.translation) })
            .accessibilityLabel(String(tile.letter))
            .accessibilityIdentifier("tile")
    }

    private func drop(tileID: Int, at point: CGPoint, moved: CGSize) {
        defer { drag = nil }
        guard abs(moved.width) + abs(moved.height) > 4 else { return }
        let target = slotFrames
            .filter { $0.value.insetBy(dx: -16, dy: -24).contains(point) }
            .min { distance($0.value, point) < distance($1.value, point) }?.key
        if let target {
            round.place(tileID: tileID, inSlot: target)
        } else if let from = round.current.slots.firstIndex(of: tileID) {
            round.removeTile(fromSlot: from)
        }
    }

    private func distance(_ rect: CGRect, _ p: CGPoint) -> CGFloat {
        hypot(rect.midX - p.x, rect.midY - p.y)
    }

    private var buttons: some View {
        HStack(spacing: 32) {
            Button {
                round.useHint()
                showHint = true
            } label: {
                Label("Pista", systemImage: "lightbulb.fill")
                    .font(.title.bold())
                    .padding(.horizontal, 36).padding(.vertical, 18)
                    .background(Capsule().fill(Color.yellow.opacity(0.35)))
            }
            .buttonStyle(.plain)

            Button {
                next()
            } label: {
                Label("Continuar", systemImage: "arrow.right")
                    .labelStyle(TrailingIconLabelStyle())
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 36).padding(.vertical, 18)
                    .background(Capsule().fill(Color.blue))
            }
            .buttonStyle(.plain)
        }
    }

    private func next() {
        round.continueToNext()
        guard round.isFinished else { return }
        do {
            try SessionRecorder.save(round: round, patient: patient, date: .now, in: context)
        } catch {
            saveFailed = true
        }
        summary = round.summary
    }
}

private struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack { configuration.title; configuration.icon }
    }
}

private struct HintView: View {
    let emoji: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 40) {
            Text(emoji)
                .font(.system(size: 220))
                .accessibilityIdentifier("hint-emoji")
            Button("Cerrar") { dismiss() }
                .font(.title.bold())
                .buttonStyle(.borderedProminent)
        }
        .padding(48)
        .presentationDetents([.medium])
    }
}
