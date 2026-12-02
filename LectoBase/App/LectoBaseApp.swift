import SwiftUI
import SwiftData

@main
struct LectoBaseApp: App {
    private let container: ModelContainer
    @State private var appMode: AppModeModel
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let uiTesting = Self.isUITesting
        let container: ModelContainer
        do {
            container = try ModelContainerFactory.make(inMemory: uiTesting)
        } catch {
            fatalError("No se pudo abrir la base de datos: \(error)")
        }
        let pinStore: PINStore = uiTesting ? InMemoryPINStore() : KeychainPINStore()
        try? LaunchPreparation.run(context: container.mainContext, pinStore: pinStore)
        if uiTesting { Self.useUITestWords(container.mainContext) }
        self.container = container
        _appMode = State(initialValue: AppModeModel(pinStore: pinStore))
    }

    /// UI tests launch with `-uitest`: a throwaway in-memory database and PIN, never the real ones.
    private static var isUITesting: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-uitest")
        #else
        false
        #endif
    }

    /// Two words with no shared letters, so UI tests can tell which word is on screen,
    /// and one sentence.
    private static func useUITestWords(_ context: ModelContext) {
        for word in (try? context.fetch(FetchDescriptor<Word>())) ?? [] { context.delete(word) }
        context.insert(Word(text: "SOL", emoji: "☀️"))
        context.insert(Word(text: "PAN", emoji: "🍞"))
        // One short level-1 sentence, so the sentence game is predictable.
        for sentence in (try? context.fetch(FetchDescriptor<Sentence>())) ?? [] { context.delete(sentence) }
        context.insert(Sentence(text: "el sol sale.", emojis: "☀️⬆️", level: 1))
        try? context.save()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appMode)
                .environment(\.locale, Locale(identifier: "es_ES"))
        }
        .modelContainer(container)
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { appMode.appMovedToBackground() }
        }
    }
}
