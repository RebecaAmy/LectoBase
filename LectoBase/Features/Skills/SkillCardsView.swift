import SwiftUI
import SwiftData

/// A patient's skill cards. Only available skills can be opened.
struct SkillCardsView: View {
    let patient: Patient

    @Environment(\.modelContext) private var context
    @Query(sort: \Word.text) private var words: [Word]
    @Query private var sentences: [Sentence]
    @State private var game: GameLaunch?
    @State private var showNoWords = false
    @State private var emptyLevel: Int?

    struct GameLaunch: Identifiable {
        let id = UUID()
        let kind: GameKind
        let round: GameRound
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                Text("Hola, \(patient.displayName)")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 24), GridItem(.flexible(), spacing: 24)], spacing: 24) {
                    ForEach(Skill.allCases) { skill in
                        SkillCard(skill: skill) { open(skill) }
                    }
                }
            }
            .padding(32)
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Añade palabras en Admin para jugar.", isPresented: $showNoWords) {
            Button("Aceptar", role: .cancel) {}
        }
        .alert(emptyLevel.map { "No hay frases del nivel \($0). Añade frases en Admin." } ?? "",
               isPresented: Binding(get: { emptyLevel != nil }, set: { if !$0 { emptyLevel = nil } })) {
            Button("Aceptar", role: .cancel) {}
        }
        .fullScreenCover(item: $game) { launch in
            OrderGameView(patient: patient, kind: launch.kind, round: launch.round)
        }
    }

    private func open(_ skill: Skill) {
        switch skill {
        case .ordenaLetras: openLetters()
        case .ordenarPalabras: openSentences()
        case .concienciaFonologica, .concienciaSilabica: return
        }
    }

    private func openSentences() {
        let settings = AppSettings.current(in: context)
        var rng = SystemRandomNumberGenerator()
        let picked = SentencePicker.pick(from: sentences.map(\.entry), level: patient.sentenceLevel,
                                         count: settings.sentencesPerSession, rng: &rng)
        guard !picked.isEmpty else {
            emptyLevel = patient.sentenceLevel
            return
        }
        let items = picked.map { PuzzleItem.sentence($0, punctuation: patient.sentencePunctuation) }
        game = GameLaunch(kind: .sentences, round: GameRound(items: items, rng: &rng))
    }

    private func openLetters() {
        guard !words.isEmpty else {
            showNoWords = true
            return
        }
        let count = AppSettings.current(in: context).wordsPerSession
        var rng = SystemRandomNumberGenerator()
        let picked = WordPicker.pick(from: words.map { WordEntry(text: $0.text, emoji: $0.emoji) }, count: count, rng: &rng)
        game = GameLaunch(kind: .letters, round: GameRound(items: picked.map(PuzzleItem.word), rng: &rng))
    }
}

private struct SkillCard: View {
    let skill: Skill
    let action: () -> Void

    private var color: Color {
        switch skill {
        case .ordenaLetras: .orange
        case .ordenarPalabras: .blue
        case .concienciaFonologica: .purple
        case .concienciaSilabica: .teal
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 18) {
                Image(systemName: skill.symbolName)
                    .font(.system(size: 64, weight: .semibold))
                Text(skill.title)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                if !skill.isAvailable {
                    Text("Próximamente")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14).padding(.vertical, 6)
                        .background(Capsule().fill(Color.secondary))
                }
            }
            .foregroundStyle(skill.isAvailable ? Color.white : Color.secondary)
            .frame(maxWidth: .infinity, minHeight: 240)
            .padding()
            .background(RoundedRectangle(cornerRadius: 28)
                .fill(skill.isAvailable ? AnyShapeStyle(color.gradient) : AnyShapeStyle(Color(.systemGray6))))
        }
        .buttonStyle(.plain)
        .disabled(!skill.isAvailable)
        .accessibilityIdentifier("skill-\(skill.rawValue)")
    }
}
