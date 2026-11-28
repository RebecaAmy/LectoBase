import SwiftUI

struct LetterGameSummaryView: View {
    let summary: SessionSummary
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            Text("¡Terminado!")
                .font(.system(size: 56, weight: .bold, design: .rounded))
            Text("\(summary.correct) de \(summary.total) correctas")
                .font(.largeTitle.weight(.semibold))
            Text("\(summary.correctWithoutHint) de \(summary.total) correctas sin pista")
                .font(.title.weight(.semibold))
                .foregroundStyle(.secondary)
            VStack(spacing: 8) {
                if summary.hintedWords.isEmpty {
                    Text("No se usó ninguna pista.")
                } else {
                    Text("Palabras con pista:").bold()
                    Text(summary.hintedWords.joined(separator: ", "))
                }
            }
            .font(.title3)
            Spacer()
            Button(action: onDone) {
                Text("Volver")
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 48).padding(.vertical, 18)
                    .background(Capsule().fill(Color.blue))
            }
            .buttonStyle(.plain)
            .padding(.bottom, 40)
        }
        .padding()
    }
}
