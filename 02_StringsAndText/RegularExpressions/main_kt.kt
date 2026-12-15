// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    var s = "This is a string"
    val r1 = Regex("^.*string$")
    if (s.matches(r1)) println("Ends with string.")
    val r2 = Regex(" a ")
    s = s.replace(r2, " another ")
    println(s)
}
