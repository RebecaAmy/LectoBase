import SwiftUI
import SwiftData
import UniformTypeIdentifiers

/// State for Exportar / Importar copia. Owned by the screen so its sheets and
/// alerts can be attached to the Form (presentations on a Section don't fire).
@Observable
@MainActor
final class BackupFlow {
    var exportFile: ExportFile?
    var showImporter = false
    var pendingImport: Data?
    var resultMessage: String?

    struct ExportFile: Identifiable {
        let url: URL
        var id: URL { url }
    }

    func export(from context: ModelContext) {
        do {
            let data = try BackupService.export(from: context)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(BackupService.fileName(for: .now))
            try data.write(to: url, options: .atomic)
            exportFile = ExportFile(url: url)
        } catch {
            resultMessage = "No se pudo crear la copia."
        }
    }

    func picked(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url)
            _ = try BackupService.decodeAndValidate(data)
            pendingImport = data
        } catch let error as BackupError {
            resultMessage = error.message
        } catch {
            resultMessage = BackupError.invalidFile.message
        }
    }

    func confirmImport(into context: ModelContext) {
        guard let data = pendingImport else { return }
        pendingImport = nil
        do {
            try BackupService.importReplacingAll(data, into: context)
            resultMessage = "Copia importada."
        } catch let error as BackupError {
            resultMessage = error.message
        } catch {
            resultMessage = "No se pudo importar la copia."
        }
    }
}

struct BackupSection: View {
    let flow: BackupFlow
    @Environment(\.modelContext) private var context

    var body: some View {
        Section {
            Button("Exportar copia", systemImage: "square.and.arrow.up") { flow.export(from: context) }
            Button("Importar copia", systemImage: "square.and.arrow.down") { flow.showImporter = true }
        } header: {
            Text("Copia de seguridad")
        } footer: {
            Text("La copia guarda pacientes, sesiones y palabras en un archivo. Guárdala en Archivos o envíala por AirDrop al Mac. El PIN no se incluye.")
        }
    }
}

extension View {
    func backupPresentations(_ flow: BackupFlow, context: ModelContext) -> some View {
        @Bindable var flow = flow
        return self
            .sheet(item: $flow.exportFile) { file in
                ActivityView(items: [file.url])
            }
            .fileImporter(isPresented: $flow.showImporter, allowedContentTypes: [.json]) { flow.picked($0) }
            .alert("Importar reemplazará todos los pacientes, sesiones y palabras de este iPad. ¿Continuar?",
                   isPresented: Binding(get: { flow.pendingImport != nil }, set: { if !$0 { flow.pendingImport = nil } })) {
                Button("Importar", role: .destructive) { flow.confirmImport(into: context) }
                Button("Cancelar", role: .cancel) { flow.pendingImport = nil }
            }
            .alert(flow.resultMessage ?? "",
                   isPresented: Binding(get: { flow.resultMessage != nil }, set: { if !$0 { flow.resultMessage = nil } })) {
                Button("Aceptar", role: .cancel) {}
            }
    }
}

/// The system share sheet.
private struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
