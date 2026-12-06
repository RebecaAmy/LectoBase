import SwiftUI
import SwiftData

/// An ordering game (*Ordena las letras*, *Ordenar las palabras*): drag the
/// scrambled pieces into the slots. Deliberately gives no feedback on whether
/// pieces are right.
struct OrderGameView: View {
    let patient: Patient
    let kind: GameKind

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var round: GameRound
    @State private var summary: SessionSummary?
    @State private var showHint = false
    @State private var confirmExit = false
    @State private var saveFailed = false

    @State private var slotFrames: [Int: CGRect] = [:]
    @State private var drag: (tileID: Int, translation: CGSize)?

    private let space = "orderGame"

    init(patient: Patient, kind: GameKind, round: GameRound) {
        self.patient = patient
        self.kind = kind
        _round = State(initialValue: round)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let summary {
                    GameSummaryView(summary: summary, kind: kind) { dismiss() }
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
                        Text("\(kind.progressLabel) \(round.currentIndex + 1) de \(round.count)")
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
        .sheet(isPresented: $showHint) { HintView(emoji: round.current.item.emoji, kind: kind) }
        .alert("No se pudo guardar el ejercicio.", isPresented: $saveFailed) {
            Button("Aceptar", role: .cancel) {}
        }
    }

    // MARK: Game

    private var game: some View {
        GeometryReader { geo in
            let puzzle = round.current
            let metrics = TileMetrics.make(kind: kind, puzzle: puzzle, width: geo.size.width)
            VStack(spacing: 0) {
                Spacer()
                slotsRow(puzzle, metrics)
                    .padding(.horizontal, TileMetrics.sidePadding / 2)
                    .zIndex(dragIsFromSlot ? 1 : 0)
                Spacer()
                poolRow(puzzle, metrics)
                    .padding(.horizontal, TileMetrics.sidePadding / 2)
                    .zIndex(dragIsFromSlot ? 0 : 1)
                Spacer()
                buttons
                    .padding(.bottom, 32)
            }
            .frame(maxWidth: .infinity)
            .coordinateSpace(name: space)
            .id(round.currentIndex)
            .onChange(of: round.currentIndex) { slotFrames = [:] }
        }
    }

    private var dragIsFromSlot: Bool {
        guard let id = drag?.tileID else { return false }
        return round.current.slots.contains(id)
    }

    private func slotsRow(_ puzzle: OrderPuzzle, _ m: TileMetrics) -> some View {
        WrapLayout(spacing: TileMetrics.spacing, lineSpacing: TileMetrics.spacing) {
            ForEach(puzzle.slots.indices, id: \.self) { slot in
                ZStack {
                    EmptySpotView(width: m.slotWidth, height: m.height)
                    if let tile = puzzle.tile(inSlot: slot) {
                        draggableTile(tile, m, width: min(m.tileWidths[tile.id], m.slotWidth))
                    }
                }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(space)) } action: { slotFrames[slot] = $0 }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("slot-\(slot)")
            }
        }
    }

    /// The pool keeps every tile's original spot, so pieces don't jump around.
    private func poolRow(_ puzzle: OrderPuzzle, _ m: TileMetrics) -> some View {
        let inPool = Set(puzzle.poolTiles.map(\.id))
        return WrapLayout(spacing: TileMetrics.spacing, lineSpacing: TileMetrics.spacing) {
            ForEach(puzzle.tiles) { tile in
                ZStack {
                    EmptySpotView(width: m.tileWidths[tile.id], height: m.height, dashed: false)
                    if inPool.contains(tile.id) {
                        draggableTile(tile, m, width: m.tileWidths[tile.id])
                    }
                }
            }
        }
    }

    private func draggableTile(_ tile: PuzzleTile, _ m: TileMetrics, width: CGFloat) -> some View {
        let isDragged = drag?.tileID == tile.id
        return TileView(text: tile.text, width: width, height: m.height, fontSize: m.fontSize)
            .scaleEffect(isDragged ? 1.1 : 1)
            .offset(isDragged ? drag!.translation : .zero)
            .zIndex(isDragged ? 1 : 0)
            .gesture(
                // Starts immediately (no long press), which is easier for young children.
                DragGesture(minimumDistance: 0, coordinateSpace: .named(space))
                    .onChanged { value in drag = (tile.id, value.translation) }
                    .onEnded { value in drop(tileID: tile.id, at: value.location, moved: value.translation) })
            .accessibilityLabel(tile.text)
            .accessibilityIdentifier("tile")
    }

    private func drop(tileID: Int, at point: CGPoint, moved: CGSize) {
        defer { drag = nil }
        guard abs(moved.width) + abs(moved.height) > 4 else { return }
        if let target = DropTargeting.slot(at: point, frames: slotFrames, slotCount: round.current.slots.count) {
            round.place(tileID: tileID, inSlot: target)
        } else if let from = round.current.slots.firstIndex(of: tileID) {
            round.removeTile(fromSlot: from)
        }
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
            let sentences = kind == .sentences
            try SessionRecorder.save(round: round, skill: kind.skill, patient: patient,
                                     level: sentences ? patient.sentenceLevel : nil,
                                     punctuation: sentences ? patient.sentencePunctuation : nil,
                                     date: .now, in: context)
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
    let kind: GameKind
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 40) {
            Text(emoji.map(String.init).joined(separator: " "))
                .font(.system(size: kind == .letters ? 220 : 160))
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .accessibilityIdentifier("hint-emoji")
            Button("Cerrar") { dismiss() }
                .font(.title.bold())
                .buttonStyle(.borderedProminent)
        }
        .padding(48)
        .presentationDetents([.medium])
    }
}
