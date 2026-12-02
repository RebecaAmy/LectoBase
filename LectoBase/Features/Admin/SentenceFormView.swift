import SwiftUI
import SwiftData

/// Add (`sentence == nil`) or edit a sentence, its emojis and its level.
struct SentenceFormView: View {
    let sentence: Sentence?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allSentences: [Sentence]
    @State private var text: String
    @State private var emojis: String
    @State private var level: Int
    @State private var error: SentenceValidationError?

    init(sentence: Sentence?) {
        self.sentence = sentence
        _text = State(initialValue: sentence?.text ?? "")
        _emojis = State(initialValue: sentence?.emojis ?? "")
        _level = State(initialValue: sentence?.level ?? 1)
    }

    /// Emojis with a space between them, for display.
    static func spaced(_ emojis: String) -> String {
        emojis.map(String.init).joined(separator: " ")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        let icons = SentenceRules.normalizeEmojis(emojis)
                        Text(icons.isEmpty ? "❔" : Self.spaced(icons)).font(.system(size: 72))
                        Text(SentenceRules.normalize(text).isEmpty ? " " : SentenceRules.normalize(text))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                if let error {
                    Section { Text(error.message).foregroundStyle(.red) }
                }
                Section {
                    TextField("Frase", text: $text)
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("Frase")
                } footer: {
                    Text("Se guarda en minúsculas. Los signos ¿ ? ¡ ! . , se colocan como piezas cuando el paciente juega con puntuación.")
                }
                Section {
                    TextField("Toca y elige de 1 a 4 emojis", text: $emojis)
                } header: {
                    Text("Emojis")
                } footer: {
                    Text("Cambia al teclado de emojis (🌐 o 😀). Es la imagen que se ve al pulsar «Pista».")
                }
                Section("Nivel") {
                    Picker("Nivel", selection: $level) {
                        ForEach(SentenceRules.levels.map { $0 }, id: \.self) { Text("\($0)").tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .autocorrectionDisabled()
            .navigationTitle(sentence == nil ? "Nueva frase" : "Editar frase")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Guardar", action: save) }
            }
        }
    }

    private func save() {
        let others = allSentences.filter { $0.id != sentence?.id }.map(\.text)
        switch SentenceRules.validate(text: text, emojis: emojis, existing: others) {
        case .failure(let e):
            error = e
        case .success(let v):
            if let sentence {
                sentence.text = v.text
                sentence.emojis = v.emojis
                sentence.level = level
            } else {
                context.insert(Sentence(text: v.text, emojis: v.emojis, level: level))
            }
            try? context.save()
            dismiss()
        }
    }
}
