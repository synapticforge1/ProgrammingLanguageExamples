// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its implicit Pair and destructuring declaration.
fun addsub(x: Int, y: Int) = (x + y) to (x - y)

fun main() {
    val (sum, difference) = addsub(33, 12) // destructuring declaration
    println("33 + 12 = $sum")
    println("33 - 12 = $difference")
}
