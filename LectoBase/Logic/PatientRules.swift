import Foundation

/// The patient form's editable state. Nombre visible follows the first name
/// until the therapist edits it.
struct PatientDraft: Equatable {
    var firstName = ""
    var lastName = ""
    var ageText = ""
    var sentenceLevel = 1
    var sentencePunctuation = false
    private(set) var displayNameEdited = false
    private var editedDisplayName = ""

    init() {}

    init(patient: Patient) {
        firstName = patient.firstName
        lastName = patient.lastName
        ageText = String(patient.age)
        sentenceLevel = patient.sentenceLevel
        sentencePunctuation = patient.sentencePunctuation
        if patient.displayName != patient.firstName {
            displayName = patient.displayName
        }
    }

    var displayName: String {
        get { displayNameEdited ? editedDisplayName : firstName }
        set { editedDisplayName = newValue; displayNameEdited = true }
    }
}

enum PatientFormError: Error, Equatable {
    case firstNameMissing, lastNameMissing, ageInvalid, displayNameMissing, displayNameTaken

    var message: String {
        switch self {
        case .firstNameMissing: "Escribe el nombre."
        case .lastNameMissing: "Escribe el apellido."
        case .ageInvalid: "Escribe una edad válida (en años)."
        case .displayNameMissing: "Escribe el nombre visible."
        case .displayNameTaken: "Ese nombre visible ya lo usa otro paciente. Cámbialo, por ejemplo «Lucía P.»."
        }
    }
}

enum PatientRules {
    static let ageRange = 1...120

    /// Case- and accent-insensitive key used to detect clashing display names.
    static func nameKey(_ s: String) -> String {
        s.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es_ES"))
    }

    /// `otherDisplayNames`: display names of every other patient (exclude the one being edited).
    static func validate(_ draft: PatientDraft, otherDisplayNames: [String])
        -> Result<(first: String, last: String, age: Int, display: String, level: Int, punctuation: Bool), PatientFormError> {
        let trim = { (s: String) in s.trimmingCharacters(in: .whitespacesAndNewlines) }
        let first = trim(draft.firstName), last = trim(draft.lastName), display = trim(draft.displayName)
        guard !first.isEmpty else { return .failure(.firstNameMissing) }
        guard !last.isEmpty else { return .failure(.lastNameMissing) }
        let ageText = trim(draft.ageText)
        guard ageText.allSatisfy({ $0.isASCII && $0.isNumber }), let age = Int(ageText), ageRange.contains(age)
        else { return .failure(.ageInvalid) }
        guard !display.isEmpty else { return .failure(.displayNameMissing) }
        let key = nameKey(display)
        guard !otherDisplayNames.map(nameKey).contains(key) else { return .failure(.displayNameTaken) }
        let level = min(max(draft.sentenceLevel, SentenceRules.levels.lowerBound), SentenceRules.levels.upperBound)
        return .success((first, last, age, display, level, draft.sentencePunctuation))
    }
}
