// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun horner(coeffs: DoubleArray, x: Double): Double {
    var sum = 0.0
    for (i in coeffs.size - 1 downTo 0) sum = sum * x + coeffs[i]
    return sum
}

fun main() {
    val coeffs = doubleArrayOf(-19.0, 7.0, -4.0, 6.0)
    println("%.0f".format(horner(coeffs, 3.0)))
}
