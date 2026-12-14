// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.PrintStream
import java.net.URLDecoder

fun main() {
    System.setOut(PrintStream(System.out, true, "UTF-8"))
    val encoded = arrayOf("http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35")
    for (e in encoded) println(URLDecoder.decode(e, "UTF-8"))
}
