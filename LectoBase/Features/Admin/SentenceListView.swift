import SwiftUI
import SwiftData

struct SentenceListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Sentence.level), SortDescriptor(\Sentence.createdAt)]) private var sentences: [Sentence]
    @State private var showNew = false
    @State private var editing: Sentence?

    var body: some View {
        List {
            if sentences.isEmpty {
                Text("No hay frases. Añade alguna para poder jugar.")
                    .foregroundStyle(.secondary)
            }
            ForEach(SentenceRules.levels.map { $0 }, id: \.self) { level in
                let inLevel = sentences.filter { $0.level == level }
                if !inLevel.isEmpty {
                    Section("Nivel \(level) (\(inLevel.count))") {
                        ForEach(inLevel) { sentence in
                            row(sentence)
                        }
                    }
                }
            }
        }
        .navigationTitle("Lista de frases")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showNew = true } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text("Añadir frase")
                    }
                    .padding(.horizontal, 6)
                }
            }
        }
        .sheet(isPresented: $showNew) { SentenceFormView(sentence: nil) }
        .sheet(item: $editing) { SentenceFormView(sentence: $0) }
    }

    private func row(_ sentence: Sentence) -> some View {
        Button { editing = sentence } label: {
            HStack(spacing: 16) {
                Text(SentenceFormView.spaced(sentence.emojis)).font(.title)
                Text(sentence.text).font(.title3.weight(.semibold))
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .swipeActions {
            Button("Eliminar", role: .destructive) {
                context.delete(sentence)
                try? context.save()
            }
        }
    }
}
