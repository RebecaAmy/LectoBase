import Foundation

/// The word list the app ships with. The therapist can change it in Admin.
enum StarterWords {
    static let all: [WordEntry] = [
        ("SOL", "☀️"), ("LUNA", "🌙"), ("NUBE", "☁️"), ("ÁRBOL", "🌳"), ("FLOR", "🌸"),
        ("CASA", "🏠"), ("CAMA", "🛏️"), ("SILLA", "🪑"), ("LLAVE", "🔑"), ("RELOJ", "⌚"),
        ("LIBRO", "📖"), ("PELOTA", "⚽"), ("NIÑO", "🧒"), ("MANO", "✋"),
        ("GATO", "🐱"), ("PERRO", "🐶"), ("PATO", "🦆"), ("OSO", "🐻"), ("LEÓN", "🦁"),
        ("PEZ", "🐟"), ("VACA", "🐮"), ("CERDO", "🐷"), ("RATÓN", "🐭"), ("CONEJO", "🐰"),
        ("MONO", "🐒"), ("PÁJARO", "🐦"),
        ("MANZANA", "🍎"), ("PERA", "🍐"), ("UVA", "🍇"), ("PLÁTANO", "🍌"), ("FRESA", "🍓"),
        ("PAN", "🍞"), ("QUESO", "🧀"), ("HUEVO", "🥚"), ("LECHE", "🥛"),
        ("TREN", "🚆"), ("CAMIÓN", "🚚"), ("BARCO", "⛵"), ("COCHE", "🚗"), ("AVIÓN", "✈️"),
    ].map { WordEntry(text: $0.0, emoji: $0.1) }
}
