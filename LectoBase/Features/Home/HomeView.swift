import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(AppModeModel.self) private var appMode
    @Environment(\.modelContext) private var context
    @Query(sort: \Patient.displayName) private var patients: [Patient]

    @State private var showPIN = false
    @State private var showNewPatient = false
    @State private var editing: Patient?
    @State private var deleting: Patient?
    @Environment(\.scenePhase) private var scenePhase

    private var modeBinding: Binding<AppMode> {
        Binding(
            get: { appMode.mode },
            set: { newMode in
                if newMode == .admin { showPIN = true } else { appMode.switchToPaciente() }
            })
    }

    var body: some View {
        Group {
            if patients.isEmpty {
                ContentUnavailableView(
                    appMode.mode == .admin ? "Pulsa «Nuevo paciente» para empezar." : "Todavía no hay pacientes.",
                    systemImage: "person.2")
            } else if appMode.mode == .paciente {
                patientList
            } else {
                adminList
            }
        }
        .navigationTitle("LectoBase")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Picker("Modo", selection: modeBinding) {
                    Text("Paciente").tag(AppMode.paciente)
                    Text("Admin").tag(AppMode.admin)
                }
                .pickerStyle(.segmented)
                .frame(width: 280)
            }
            if appMode.mode == .admin {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(value: Route.settings) {
                        Label("Ajustes", systemImage: "gearshape")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showNewPatient = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "person.badge.plus")
                            Text("Nuevo paciente")
                        }
                        .padding(.horizontal, 6)
                    }
                }
            }
        }
        .onChange(of: appMode.mode) { _, mode in
            // Leaving Admin (e.g. the iPad was locked) closes every Admin form and alert,
            // so a child never sees patient data or a pending "Eliminar".
            if mode == .paciente {
                showNewPatient = false
                editing = nil
                deleting = nil
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // An alert can't be closed once the app is in the background, so the
            // delete confirmation is cancelled as soon as the app starts to leave.
            if phase != .active { deleting = nil }
        }
        .sheet(isPresented: $showPIN) { PINEntryView() }
        .sheet(isPresented: $showNewPatient) { PatientFormView(patient: nil) }
        .sheet(item: $editing) { PatientFormView(patient: $0) }
        .alert(
            deleting.map { "¿Eliminar a \($0.fullName)? Se borrará también todo su historial." } ?? "",
            isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })
        ) {
            Button("Eliminar", role: .destructive) {
                if let p = deleting {
                    context.delete(p)
                    try? context.save()
                }
                deleting = nil
            }
            Button("Cancelar", role: .cancel) { deleting = nil }
        }
    }

    private var patientList: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 24)], spacing: 24) {
                ForEach(patients) { patient in
                    NavigationLink(value: Route.skills(patient)) {
                        VStack(spacing: 14) {
                            Avatar(name: patient.displayName, size: 96)
                            Text(patient.displayName)
                                .font(.title.weight(.semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .background(RoundedRectangle(cornerRadius: 24).fill(Color(.secondarySystemBackground)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(32)
        }
    }

    private var adminList: some View {
        List {
            ForEach(patients.sorted { $0.fullName.localizedCompare($1.fullName) == .orderedAscending }) { patient in
                NavigationLink(value: Route.progress(patient)) {
                    HStack(spacing: 16) {
                        Avatar(name: patient.displayName, size: 44)
                        VStack(alignment: .leading) {
                            Text(patient.fullName).font(.title3)
                            Text(patient.displayName == patient.firstName
                                 ? "\(patient.age) años · nivel \(patient.sentenceLevel)"
                                 : "\(patient.age) años · nivel \(patient.sentenceLevel) · se muestra como «\(patient.displayName)»")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .swipeActions {
                    Button("Eliminar", role: .destructive) { deleting = patient }
                    Button("Editar") { editing = patient }.tint(.blue)
                }
                .contextMenu {
                    Button("Editar", systemImage: "pencil") { editing = patient }
                    Button("Eliminar", systemImage: "trash", role: .destructive) { deleting = patient }
                }
            }
        }
    }
}

/// A coloured circle with the first letter of a name.
struct Avatar: View {
    let name: String
    let size: CGFloat

    private static let colors: [Color] = [.orange, .pink, .purple, .blue, .teal, .green, .indigo, .red]

    var body: some View {
        let index = abs(name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }) % Self.colors.count
        Circle()
            .fill(Self.colors[index].gradient)
            .frame(width: size, height: size)
            .overlay(
                Text(name.first.map(String.init) ?? "?")
                    .font(.system(size: size * 0.45, weight: .bold, design: .rounded))
                    .foregroundStyle(.white))
            .accessibilityHidden(true)
    }
}
