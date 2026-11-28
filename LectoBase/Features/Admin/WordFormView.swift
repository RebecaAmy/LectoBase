import SwiftUI
import SwiftData

/// Add (`word == nil`) or edit a word and its emoji.
struct WordFormView: View {
    let word: Word?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allWords: [Word]
    @State private var text: String
    @State private var emoji: String
    @State private var error: WordValidationError?

    init(word: Word?) {
        self.word = word
        _text = State(initialValue: word?.text ?? "")
        _emoji = State(initialValue: word?.emoji ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Text(emoji.isEmpty ? "❔" : emoji).font(.system(size: 96))
                            Text(WordRules.normalize(text).isEmpty ? " " : WordRules.normalize(text))
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                Section {
                    TextField("Palabra", text: $text)
                        .textInputAutocapitalization(.characters)
                } header: {
                    Text("Palabra")
                }
                Section {
                    TextField("Toca y elige un emoji", text: $emoji)
                } header: {
                    Text("Emoji")
                } footer: {
                    Text("Cambia al teclado de emojis (🌐 o 😀) y elige uno. Es la imagen que se ve al pulsar «Pista».")
                }
                if let error {
                    Section { Text(error.message).foregroundStyle(.red) }
                }
            }
            .autocorrectionDisabled()
            .navigationTitle(word == nil ? "Nueva palabra" : "Editar palabra")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Guardar", action: save) }
            }
        }
    }

    private func save() {
        let others = allWords.filter { $0.id != word?.id }.map(\.text)
        switch WordRules.validate(text: text, emoji: emoji, existing: others) {
        case .failure(let e):
            error = e
        case .success(let v):
            if let word {
                word.text = v.text
                word.emoji = v.emoji
            } else {
                context.insert(Word(text: v.text, emoji: v.emoji))
            }
            try? context.save()
            dismiss()
        }
    }
}
