val replacements = mapOf(
    "ch" to "χ", "th" to "θ", "ps" to "φ", "ph" to "f", "Ch" to "Χ",
    "Th" to "Θ", "Ps" to "Ψ", "Ph" to "F", "ee" to "h", "ck" to "κ", "rh" to "r", "kh" to "χ",
    "Kh" to "X", "oo" to "w", "a" to "α", "b" to "β", "c" to "\u03BA", "d" to "δ", "e" to "ε",
    "f" to "φ", "g" to "γ", "h" to "η", "i" to "ι", "j" to "ι", "k" to "κ", "l" to "λ",
    "m" to "μ", "n" to "ν", "o" to "o", "p" to "π", "q" to "κ", "r" to "ρ", "s" to "σ",
    "t" to "τ", "u" to "υ", "v" to "β", "w" to "ω", "x" to "ξ", "y" to "υ", "z" to "ζ",
    "D" to "Δ", "F" to "Φ", "G" to "Γ", "J" to "I", "L" to "Λ", "P" to "Π", "Q" to "Κ",
    "R" to "Ρ", "S" to "Σ", "Y" to "U", "W" to "Ω", "X" to "Ξ"
)
val pattern = replacements.keys.joinToString("|").toRegex()
val english = """
I was looking at some rhododendrons in my back garden,
dressed in my khaki shorts, when the telephone rang.
As I answered it, I cheerfully glimpsed that the July sun
caused a fragment of black pine wax to ooze on the velvet quilt
laying in my patio.
""".trimIndent()

println(english.replace(pattern) { match -> replacements[match.value] ?: "" }.replace(Regex("σ(\\b)"), "ς"))


