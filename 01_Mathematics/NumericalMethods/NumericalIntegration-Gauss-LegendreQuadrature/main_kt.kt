// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The rule runs for 3 to 9 nodes. The listing of the roots and weights is left out.
import java.lang.Math.*
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

class Legendre(val N: Int) {
    fun evaluate(n: Int, x: Double) = (n downTo 1).fold(c[n][n]) { s, i -> s * x + c[n][i - 1] }

    fun diff(n: Int, x: Double) = n * (x * evaluate(n, x) - evaluate(n - 1, x)) / (x * x - 1)

    fun integrate(f: (Double) -> Double, a: Double, b: Double): Double {
        val c1 = (b - a) / 2
        val c2 = (b + a) / 2
        return c1 * (0 until N).fold(0.0) { s, i -> s + weights[i] * f(c1 * roots[i] + c2) }
    }

    private val roots = DoubleArray(N)
    private val weights = DoubleArray(N)
    private val c = Array(N + 1) { DoubleArray(N + 1) }    // coefficients

    init {
        // coefficients:
        c[0][0] = 1.0
        c[1][1] = 1.0
        for (n in 2..N) {
            c[n][0] = (1 - n) * c[n - 2][0] / n
            for (i in 1..n)
                c[n][i] = ((2 * n - 1) * c[n - 1][i - 1] - (n - 1) * c[n - 2][i]) / n
        }

        // roots:
        var x: Double
        var x1: Double
        for (i in 1..N) {
            x = cos(PI * (i - 0.25) / (N + 0.5))
            // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
            do {
                x1 = x
                x -= evaluate(N, x) / diff(N, x)
            } while (abs(x - x1) > 1e-14)

            x1 = diff(N, x)
            roots[i - 1] = x
            weights[i - 1] = 2 / ((1 - x * x) * x1 * x1)
        }
    }
}

// 10 significant digits without trailing zeros
// Note (Kotlin/JVM): %.10g keeps trailing zeros (19.85369200), unlike C's, so BigDecimal rounds and strips them.
fun fmt(x: Double): String =
    BigDecimal(x).round(MathContext(10, RoundingMode.HALF_EVEN)).stripTrailingZeros().toPlainString()

fun main() {
    for (n in 3..9) {
        val legendre = Legendre(n)
        println("$n   ${fmt(legendre.integrate(Math::exp, -3.0, 3.0))}")
    }
}
