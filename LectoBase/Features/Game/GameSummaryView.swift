import SwiftUI

struct GameSummaryView: View {
    let summary: SessionSummary
    let kind: GameKind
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
                if summary.hinted.isEmpty {
                    Text("No se usó ninguna pista.")
                } else {
                    Text(kind.hintedTitle).bold()
                    // Sentences may contain commas, so they go one per line.
                    Text(summary.hinted.joined(separator: kind == .letters ? ", " : "\n"))
                        .multilineTextAlignment(.center)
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
