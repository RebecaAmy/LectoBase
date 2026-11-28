import SwiftUI

enum Route: Hashable {
    case skills(Patient)
    case progress(Patient)
    case settings
}

struct RootView: View {
    @Environment(AppModeModel.self) private var appMode
    @State private var path: [Route] = []

    var body: some View {
        if appMode.needsPINSetup {
            CreatePINView()
        } else {
            NavigationStack(path: $path) {
                HomeView()
                    .navigationDestination(for: Route.self) { route in
                        switch route {
                        case .skills(let patient): SkillCardsView(patient: patient)
                        case .progress(let patient): PatientProgressView(patient: patient)
                        case .settings: SettingsView()
                        }
                    }
            }
            .onChange(of: appMode.mode) { _, mode in
                // Never leave a child on an Admin screen.
                if mode == .paciente { path.removeAll() }
            }
        }
    }
}

// Placeholders replaced in later tasks.
struct SkillCardsView: View {
    let patient: Patient
    var body: some View { Text("Hola, \(patient.displayName)") }
}

struct PatientProgressView: View {
    let patient: Patient
    var body: some View { Text(patient.fullName) }
}

struct SettingsView: View {
    var body: some View { Text("Ajustes") }
}
