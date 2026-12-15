// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    val s = "abcdefgh"
    val n = 2
    val m = 3
    val c = 'd'
    val z = "cd"
    var i: Int
    println(s.substring(n - 1, n - 1 + m))
    println(s.substring(n - 1))
    println(s.dropLast(1))
    i = s.indexOf(c)
    println(s.substring(i, i + m))
    i = s.indexOf(z)
    println(s.substring(i, i + m))
}
