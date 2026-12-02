import SwiftUI
import SwiftData

struct WordListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Word.text) private var words: [Word]
    @State private var showNew = false
    @State private var editing: Word?

    var body: some View {
        List {
            if words.isEmpty {
                Text("No hay palabras. Añade alguna para poder jugar.")
                    .foregroundStyle(.secondary)
            }
            ForEach(words) { word in
                Button { editing = word } label: {
                    HStack(spacing: 16) {
                        Text(word.emoji).font(.largeTitle)
                        Text(word.text).font(.title3.weight(.semibold))
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .swipeActions {
                    Button("Eliminar", role: .destructive) {
                        context.delete(word)
                        try? context.save()
                    }
                }
            }
        }
        .navigationTitle("Lista de palabras")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showNew = true } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text("Añadir palabra")
                    }
                    .padding(.horizontal, 6)
                }
            }
        }
        .sheet(isPresented: $showNew) { WordFormView(word: nil) }
        .sheet(item: $editing) { WordFormView(word: $0) }
    }
}
