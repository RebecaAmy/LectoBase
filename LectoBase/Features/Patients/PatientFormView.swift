import SwiftUI
import SwiftData

/// Admin form to add (`patient == nil`) or edit a patient.
struct PatientFormView: View {
    let patient: Patient?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allPatients: [Patient]
    @State private var draft: PatientDraft
    @State private var error: PatientFormError?

    init(patient: Patient?) {
        self.patient = patient
        _draft = State(initialValue: patient.map(PatientDraft.init(patient:)) ?? PatientDraft())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nombre", text: $draft.firstName)
                        .textContentType(.givenName)
                    TextField("Apellido", text: $draft.lastName)
                        .textContentType(.familyName)
                    TextField("Edad", text: $draft.ageText)
                        .keyboardType(.numberPad)
                }
                Section {
                    TextField("Nombre visible", text: $draft.displayName)
                } header: {
                    Text("Nombre visible")
                } footer: {
                    Text("Es el nombre que se ve en el modo Paciente. Cámbialo si dos pacientes se llaman igual, por ejemplo «Lucía P.».")
                }
                Section {
                    Stepper(value: $draft.sentenceLevel, in: SentenceRules.levels) {
                        Text("Nivel de frases: \(draft.sentenceLevel)")
                    }
                    Toggle("Puntuación en las frases", isOn: $draft.sentencePunctuation)
                } header: {
                    Text("Ordenar las palabras")
                } footer: {
                    Text("Con puntuación, los signos (¿ ? ¡ ! . ,) también se colocan.")
                }
                if let error {
                    Section {
                        Text(error.message).foregroundStyle(.red)
                    }
                }
            }
            .autocorrectionDisabled()
            .navigationTitle(patient == nil ? "Nuevo paciente" : "Editar paciente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: save)
                }
            }
        }
    }

    private func save() {
        let others = allPatients.filter { $0.id != patient?.id }.map(\.displayName)
        switch PatientRules.validate(draft, otherDisplayNames: others) {
        case .failure(let e):
            error = e
        case .success(let v):
            if let patient {
                patient.firstName = v.first
                patient.lastName = v.last
                patient.age = v.age
                patient.displayName = v.display
                patient.sentenceLevel = v.level
                patient.sentencePunctuation = v.punctuation
            } else {
                let new = Patient(firstName: v.first, lastName: v.last, age: v.age, displayName: v.display)
                new.sentenceLevel = v.level
                new.sentencePunctuation = v.punctuation
                context.insert(new)
            }
            try? context.save()
            dismiss()
        }
    }
}
