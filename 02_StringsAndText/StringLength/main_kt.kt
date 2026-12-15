// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Transliterated from main_java.java (Rosetta Code's Kotlin solution counts UTF-16 units only). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.PrintStream

fun main() {
    val out = PrintStream(System.out, true, "UTF-8")
    for (s in listOf("Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢")) {
        val byteLength = s.toByteArray(Charsets.UTF_8).size
        val charLength = s.codePointCount(0, s.length) // s.length counts UTF-16 units
        out.println("$s: $byteLength bytes, $charLength characters")
    }
}
