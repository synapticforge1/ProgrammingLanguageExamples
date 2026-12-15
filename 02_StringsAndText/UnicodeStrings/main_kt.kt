// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
fun main() {
    val åäö = "abcdé" // Unicode is allowed in identifiers
    println(åäö.codePointBefore(åäö.length))
}
