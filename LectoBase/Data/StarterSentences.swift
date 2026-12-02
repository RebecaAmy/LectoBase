import Foundation

/// Starter sentences, 8 per level, following the therapist's progression:
/// 1 three words · 2 four words (negatives, questions) · 3 five–six words (place, object)
/// · 4 complements, adjectives, two actions · 5 connectors, pronouns, subordinates.
enum StarterSentences {
    static let all: [SentenceEntry] = [
        // Nivel 1
        .init(text: "el niño come.", emojis: "👦🍽️", level: 1),
        .init(text: "mamá lee libros.", emojis: "👩📖", level: 1),
        .init(text: "el gato duerme.", emojis: "🐱😴", level: 1),
        .init(text: "papá bebe agua.", emojis: "👨💧", level: 1),
        .init(text: "la niña salta.", emojis: "👧🤸", level: 1),
        .init(text: "el perro corre.", emojis: "🐶🏃", level: 1),
        .init(text: "ana pinta flores.", emojis: "👧🎨🌸", level: 1),
        .init(text: "el pájaro canta.", emojis: "🐦🎵", level: 1),
        // Nivel 2
        .init(text: "el niño come bocadillo.", emojis: "👦🥪", level: 2),
        .init(text: "la niña bebe leche.", emojis: "👧🥛", level: 2),
        .init(text: "el perro no ladra.", emojis: "🐶🤫", level: 2),
        .init(text: "¿dónde está el gato?", emojis: "🐱❓", level: 2),
        .init(text: "mi abuelo lee cuentos.", emojis: "👴📖", level: 2),
        .init(text: "el sol no sale.", emojis: "☀️🚫", level: 2),
        .init(text: "¿quién come la manzana?", emojis: "🍎❓", level: 2),
        .init(text: "la vaca come hierba.", emojis: "🐄🌿", level: 2),
        // Nivel 3
        .init(text: "el niño juega en el parque.", emojis: "👦⚽🌳", level: 3),
        .init(text: "la niña come una manzana.", emojis: "👧🍎", level: 3),
        .init(text: "mi gato duerme en la cama.", emojis: "🐱🛏️", level: 3),
        .init(text: "papá lleva a ana al cole.", emojis: "👨👧🏫", level: 3),
        .init(text: "el perro no quiere comer.", emojis: "🐶🚫🍖", level: 3),
        .init(text: "¿vamos a la playa hoy?", emojis: "🏖️❓", level: 3),
        .init(text: "los pájaros vuelan muy alto.", emojis: "🐦☁️", level: 3),
        .init(text: "mamá compra pan en la tienda.", emojis: "👩🍞🏪", level: 3),
        // Nivel 4
        .init(text: "el perro grande corre por el parque.", emojis: "🐶🌳", level: 4),
        .init(text: "la niña pequeña bebe leche caliente.", emojis: "👧🥛♨️", level: 4),
        .init(text: "mi hermano se lava los dientes y se peina.", emojis: "👦🪥💇", level: 4),
        .init(text: "el gato negro duerme en el sofá azul.", emojis: "🐈‍⬛🛋️", level: 4),
        .init(text: "la abuela hace una tarta de chocolate.", emojis: "👵🎂🍫", level: 4),
        .init(text: "el niño no quiere comer verduras verdes.", emojis: "👦🚫🥦", level: 4),
        .init(text: "¿has visto mi pelota roja?", emojis: "🔴⚽❓", level: 4),
        .init(text: "ana se pone el abrigo y sale a la calle.", emojis: "👧🧥🚶", level: 4),
        // Nivel 5
        .init(text: "cuando llueve, me pongo las botas.", emojis: "🌧️👢", level: 5),
        .init(text: "el niño come porque tiene hambre.", emojis: "👦🍽️😋", level: 5),
        .init(text: "si hace sol, vamos a la playa.", emojis: "☀️🏖️", level: 5),
        .init(text: "la niña que lleva gafas es mi amiga.", emojis: "👧👓", level: 5),
        .init(text: "no salgo a jugar porque estoy cansado.", emojis: "😴🏠", level: 5),
        .init(text: "mamá me dice que recoja mis juguetes.", emojis: "👩🧸", level: 5),
        .init(text: "¿sabes dónde he dejado las llaves?", emojis: "🔑❓", level: 5),
        .init(text: "aunque hace frío, el perro quiere pasear.", emojis: "🥶🐶", level: 5),
    ]
}
