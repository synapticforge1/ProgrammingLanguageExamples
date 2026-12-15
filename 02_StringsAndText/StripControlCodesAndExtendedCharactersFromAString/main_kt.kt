// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for current Kotlin (Char.code) and the shared test data (one string, both results). See ATTRIBUTION.md.
import java.io.PrintStream

fun String.strip(extendedChars: Boolean = false): String {
    val sb = StringBuilder()
    for (c in this) {
        val i = c.code
        if (i in 32..126 || (!extendedChars && i >= 128)) sb.append(c)
    }
    return sb.toString()
}

fun main() {
    val s = "\b" + "a\u0000b\n\rc\u000cdÃ"
    val out = PrintStream(System.out, true, "UTF-8")
    out.println(s.strip(false))
    out.println(s.strip(true))
}
