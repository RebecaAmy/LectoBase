import SwiftUI

struct ChangePINView: View {
    @Environment(AppModeModel.self) private var appMode
    @Environment(\.dismiss) private var dismiss

    private enum Step { case current, new, repeatNew }
    @State private var step = Step.current
    @State private var newPIN = ""
    @State private var message: String?

    private var title: String {
        switch step {
        case .current: "PIN actual"
        case .new: "PIN nuevo"
        case .repeatNew: "Repite el PIN nuevo"
        }
    }

    var body: some View {
        NavigationStack {
            PINPad(title: title, message: message) { pin in
                switch step {
                case .current:
                    if appMode.isCurrentPIN(pin) {
                        step = .new; message = nil
                    } else {
                        message = "PIN incorrecto"
                    }
                case .new:
                    newPIN = pin; step = .repeatNew; message = nil
                case .repeatNew:
                    guard pin == newPIN else {
                        step = .new; newPIN = ""; message = "Los PIN no coinciden."
                        return
                    }
                    do {
                        try appMode.changePIN(to: pin)
                        dismiss()
                    } catch {
                        step = .new; newPIN = ""; message = "No se pudo guardar el PIN. Inténtalo de nuevo."
                    }
                }
            }
            .navigationTitle("Cambiar PIN")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
            }
        }
    }
}
