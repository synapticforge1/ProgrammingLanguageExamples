// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun swapcase(s: String) = s.map { if (it.isUpperCase()) it.lowercaseChar() else it.uppercaseChar() }.joinToString("")

fun capitalize(s: String) = s.lowercase().replaceFirstChar { it.uppercase() }

// like Python's str.title(): a letter after a non-letter starts a word
fun title(s: String): String {
    val sb = StringBuilder()
    var prevAlpha = false
    for (c in s) {
        val a = c.isLetter()
        sb.append(if (a) (if (prevAlpha) c.lowercaseChar() else c.uppercaseChar()) else c)
        prevAlpha = a
    }
    return sb.toString()
}

// like Python's string.capwords(): capitalize each space-separated word
fun capwords(s: String) = s.split(" ").joinToString(" ") { capitalize(it) }

fun main() {
    val s = "alphaBETA"
    println(s.uppercase())
    println(s.lowercase())
    println(swapcase(s))
    println(capitalize("fOo bAR"))
    println(title("fOo bAR"))
    println(capwords("fOo bAR"))
    println(title("foo's bar"))
    println(capwords("foo's bar"))
}
