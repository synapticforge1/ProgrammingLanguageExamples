// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    for (s in listOf("knights", "socks", "brooms")) {
        println("['${s.drop(1)}', '${s.dropLast(1)}', '${s.drop(1).dropLast(1)}']")
    }
}
