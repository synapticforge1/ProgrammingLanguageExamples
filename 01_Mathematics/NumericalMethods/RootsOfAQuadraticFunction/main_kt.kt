// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Numbers print rounded to 14 significant digits (D74), because the last digits depend on the form of the formula.
import java.lang.Math.*
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

// 14 significant digits, an exact tie going to the even digit, written like Python's repr (1.0E9 becomes
// 1000000000.0 and 1.0E-9 becomes 1e-09); a Complex prints itself
fun num(x: Any): String {
    if (x !is Double) return x.toString()
    val v = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN))
    val s = v.toDouble().toString()
    if ('E' !in s) return s
    if (abs(x) >= 1.0) {
        val p = v.stripTrailingZeros().toPlainString()
        return if ('.' in p) p else "$p.0"
    }
    return s.replace(".0E", "E").replace(Regex("E-(\\d)$"), "E-0$1").replace('E', 'e')
}

data class Equation(val a: Double, val b: Double, val c: Double) {
    override fun toString() = "Equation(${num(a)}, ${num(b)}, ${num(c)})"

    data class Complex(val r: Double, val i: Double) {
        override fun toString() = when {
            i == 0.0 -> num(r)
            r == 0.0 -> "${num(i)}i"
            else -> "${num(r)} + ${num(i)}i"
        }
    }

    data class Solution(val x1: Any, val x2: Any) {
        override fun toString() = when(x1) {
            x2 -> "X1,2 = ${num(x1)}"
            else -> "X1 = ${num(x1)}, X2 = ${num(x2)}"
        }
    }

    val quadraticRoots by lazy {
        val _2a = a + a
        val d = b * b - 4.0 * a * c  // discriminant
        if (d < 0.0) {
            val r = -b / _2a
            val i = sqrt(-d) / _2a
            Solution(Complex(r, i), Complex(r, -i))
        } else {
            // avoid calculating -b +/- sqrt(d), to avoid any
            // subtractive cancellation when it is near zero.
            val r = if (b < 0.0) (-b + sqrt(d)) / _2a else (-b - sqrt(d)) / _2a
            Solution(r, c / (a * r))
        }
    }
}

fun main() {
    val equations = listOf(Equation(1.0, 22.0, -1323.0),   // two distinct real roots
                           Equation(6.0, -23.0, 20.0),     //  with a != 1.0
                           Equation(1.0, -1.0e9, 1.0),     //  with one root near zero
                           Equation(1.0, 2.0, 1.0),        // one real root (double root)
                           Equation(1.0, 0.0, 1.0),        // two imaginary roots
                           Equation(1.0, 1.0, 1.0))        // two complex roots

    equations.forEach { println("$it\n" + it.quadraticRoots) }
}
