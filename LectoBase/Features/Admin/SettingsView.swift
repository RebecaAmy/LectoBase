import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var settingsRows: [AppSettings]
    @Query private var words: [Word]
    @Query private var sentences: [Sentence]
    @State private var showChangePIN = false
    @State private var backup = BackupFlow()

    private var settings: AppSettings { settingsRows.first ?? AppSettings.current(in: context) }

    var body: some View {
        Form {
            Section("Ejercicio") {
                Stepper(value: Binding(get: { settings.wordsPerSession },
                                       set: { settings.wordsPerSession = $0; try? context.save() }),
                        in: 1...50) {
                    Text("Palabras por sesión: \(settings.wordsPerSession)")
                }
                Stepper(value: Binding(get: { settings.sentencesPerSession },
                                       set: { settings.sentencesPerSession = $0; try? context.save() }),
                        in: 1...50) {
                    Text("Frases por sesión: \(settings.sentencesPerSession)")
                }
            }
            Section("Palabras y frases") {
                NavigationLink("Lista de palabras (\(words.count))") { WordListView() }
                NavigationLink("Lista de frases (\(sentences.count))") { SentenceListView() }
            }
            Section("Seguridad") {
                Button("Cambiar PIN") { showChangePIN = true }
            }
            BackupSection(flow: backup)
        }
        .navigationTitle("Ajustes")
        .backupPresentations(backup, context: context)
        .sheet(isPresented: $showChangePIN) { ChangePINView() }
    }
}
