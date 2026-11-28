import SwiftUI

/// Asks for the PIN before entering Admin.
struct PINEntryView: View {
    @Environment(AppModeModel.self) private var appMode
    @Environment(\.dismiss) private var dismiss
    @State private var message: String?

    var body: some View {
        NavigationStack {
            PINPad(title: "Introduce el PIN", message: message) { pin in
                if appMode.requestAdmin(pin: pin) {
                    dismiss()
                } else {
                    message = "PIN incorrecto"
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}
