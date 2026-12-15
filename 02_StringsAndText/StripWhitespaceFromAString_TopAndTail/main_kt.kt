// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun show(s: String) {
    println("'" + s.replace("\t", "\\t").replace("\r", "\\r").replace("\n", "\\n") + "'")
}

fun main(args: Array<String>) {
    val s = " \t \r \n String with spaces  \t  \r  \n  "
    show(s)
    show(s.trimStart())
    show(s.trimEnd())
    show(s.trim())
}
