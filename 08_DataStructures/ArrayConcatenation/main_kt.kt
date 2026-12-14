// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    val a = intArrayOf(1, 2, 3, 4, 5)
    val b = intArrayOf(6, 6, 6, 6, 6)
    val c = a + b
    println("${a.contentToString()} ~ ${b.contentToString()} => ${c.contentToString()}")
}
