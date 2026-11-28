import SwiftUI

/// Four dots and a large number pad. Calls `onComplete` with the 4 digits, then clears.
struct PINPad: View {
    let title: String
    var message: String?
    let onComplete: (String) -> Void

    @State private var entry = ""

    private let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["", "0", "⌫"]]

    var body: some View {
        VStack(spacing: 28) {
            Text(title)
                .font(.title.bold())
                .multilineTextAlignment(.center)
            HStack(spacing: 20) {
                ForEach(0..<PINRules.length, id: \.self) { i in
                    Circle()
                        .strokeBorder(.primary, lineWidth: 2)
                        .background(Circle().fill(i < entry.count ? Color.primary : .clear))
                        .frame(width: 22, height: 22)
                }
            }
            .accessibilityLabel("\(entry.count) de \(PINRules.length) cifras")
            Text(message ?? " ")
                .font(.headline)
                .foregroundStyle(.red)
            VStack(spacing: 14) {
                ForEach(rows, id: \.self) { row in
                    HStack(spacing: 14) {
                        ForEach(row, id: \.self) { key in
                            keyButton(key)
                        }
                    }
                }
            }
        }
        .padding()
    }

    @ViewBuilder
    private func keyButton(_ key: String) -> some View {
        if key.isEmpty {
            Color.clear.frame(width: 84, height: 84)
        } else {
            Button {
                tap(key)
            } label: {
                Group {
                    if key == "⌫" {
                        Image(systemName: "delete.left").accessibilityLabel("Borrar")
                    } else {
                        Text(key)
                    }
                }
                .font(.title.weight(.semibold))
                .frame(width: 84, height: 84)
                .background(Circle().fill(Color(.secondarySystemBackground)))
            }
            .buttonStyle(.plain)
        }
    }

    private func tap(_ key: String) {
        if key == "⌫" {
            if !entry.isEmpty { entry.removeLast() }
            return
        }
        guard entry.count < PINRules.length else { return }
        entry.append(key)
        if entry.count == PINRules.length {
            let pin = entry
            entry = ""
            onComplete(pin)
        }
    }
}
