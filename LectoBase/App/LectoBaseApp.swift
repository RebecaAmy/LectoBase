import SwiftUI
import SwiftData

@main
struct LectoBaseApp: App {
    private let container: ModelContainer
    @State private var appMode: AppModeModel
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let container: ModelContainer
        do {
            container = try ModelContainerFactory.make()
        } catch {
            fatalError("No se pudo abrir la base de datos: \(error)")
        }
        let pinStore = KeychainPINStore()
        try? LaunchPreparation.run(context: container.mainContext, pinStore: pinStore)
        self.container = container
        _appMode = State(initialValue: AppModeModel(pinStore: pinStore))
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
