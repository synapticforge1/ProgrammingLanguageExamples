// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.PrintStream

val replacements = linkedMapOf(
    "ch" to "χ", "th" to "θ", "ps" to "ψ", "ph" to "φ", "Ch" to "Χ", "Th" to "Θ", "Ps" to "Ψ", "Ph" to "Φ",
    "ee" to "η", "ck" to "κ", "rh" to "ρ", "kh" to "χ", "Kh" to "Χ", "oo" to "ω",
    "a" to "α", "b" to "β", "c" to "κ", "d" to "δ", "e" to "ε", "f" to "φ", "g" to "γ", "h" to "η", "i" to "ι",
    "j" to "ι", "k" to "κ", "l" to "λ", "m" to "μ", "n" to "ν", "o" to "ο", "p" to "π", "q" to "κ", "r" to "ρ",
    "s" to "σ", "t" to "τ", "u" to "υ", "v" to "β", "w" to "ω", "x" to "ξ", "y" to "υ", "z" to "ζ",
    "D" to "Δ", "F" to "Φ", "G" to "Γ", "J" to "Ι", "L" to "Λ", "P" to "Π", "Q" to "Κ", "R" to "Ρ", "S" to "Σ",
    "Y" to "Υ", "W" to "Ω", "X" to "Ξ", "A" to "Α", "B" to "Β", "C" to "Κ", "E" to "Ε", "H" to "Η", "I" to "Ι",
    "K" to "Κ", "M" to "Μ", "N" to "Ν", "O" to "Ο", "T" to "Τ", "U" to "Υ", "V" to "Β", "Z" to "Ζ"
)

fun main() {
    val pattern = Regex(replacements.keys.joinToString("|") { Regex.escape(it) })
    val english = "I was looking at some rhododendrons in my back garden,\n" +
        "dressed in my khaki shorts, when the telephone rang.\n" +
        "As I answered it, I cheerfully glimpsed that the July sun\n" +
        "caused a fragment of black pine wax to ooze on the velvet quilt\n" +
        "laying in my patio."
    val greek = pattern.replace(english) { replacements.getValue(it.value) }
        .replace(Regex("σ(?!\\p{L})"), "ς")
    PrintStream(System.out, true, "UTF-8").println(greek)
}
