// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main(args: Array<String>) {
    val input = "Hello,How,Are,You,Today"
    println(input.split(',').joinToString("."))
}
