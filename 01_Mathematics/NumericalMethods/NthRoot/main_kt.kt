// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
import java.math.BigDecimal
import java.math.RoundingMode

fun nthRoot(x: Double, n: Int): Double {
    if (n < 2) throw IllegalArgumentException("n must be more than 1")
    if (x <= 0.0) throw IllegalArgumentException("x must be positive")
    val np = n - 1
    fun iter(g: Double) = (np * g + x / Math.pow(g, np.toDouble())) / n
    var g1 = x
    var g2 = iter(g1)
    while (g1 != g2) {
        g1 = iter(g1)
        g2 = iter(iter(g2))
    }
    return g1
}

fun rootName(n: Int) = when (n) {
    1 -> "identity"
    2 -> "square root"
    3 -> "cube root"
    else -> "${n}th root"
}

fun main() {
    val inputs = arrayOf(Triple(10, 5, 34), Triple(20, 10, 42), Triple(30, 2, 5)) // precision, n, x
    println("Nth Root:")
    println("-".repeat(50))
    for ((precision, n, x) in inputs) {
        val desc = "${rootName(n)} of $x at precision $precision"
        // Note (Kotlin on the JVM): String.format fills up with zeros after the shortest form of a double, so BigDecimal prints the exact value.
        val result = BigDecimal(nthRoot(x.toDouble(), n)).setScale(precision, RoundingMode.HALF_EVEN)
        println("${desc.padEnd(40)} -> ${result.toPlainString()}")
    }
}
