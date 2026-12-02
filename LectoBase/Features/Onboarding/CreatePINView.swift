import SwiftUI

/// First launch: create the 4-digit Admin PIN (entered twice).
struct CreatePINView: View {
    @Environment(AppModeModel.self) private var appMode
    @State private var firstPIN: String?
    @State private var message: String?

    var body: some View {
        VStack(spacing: 24) {
            Text("Te damos la bienvenida a LectoBase")
                .font(.largeTitle.bold())
            Text("El PIN protege el modo Admin, donde están los datos de los pacientes.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 520)
            PINPad(title: firstPIN == nil ? "Crea un PIN de 4 cifras" : "Repite el PIN",
                   message: message) { pin in
                if let first = firstPIN {
                    if first == pin {
                        do {
                            try appMode.createPIN(pin)
                        } catch {
                            firstPIN = nil
                            message = "No se pudo guardar el PIN. Inténtalo de nuevo."
                        }
                    } else {
                        firstPIN = nil
                        message = "Los PIN no coinciden."
                    }
                } else {
                    firstPIN = pin
                    message = nil
                }
            }
        }
        .padding()
    }
}
