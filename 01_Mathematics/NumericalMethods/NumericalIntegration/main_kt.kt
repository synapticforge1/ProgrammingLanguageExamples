// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
import java.util.Locale

typealias Func = (Double) -> Double

fun integrate(name: String, a: Double, b: Double, n: Int, f: Func) {
    val h = (b - a) / n
    val sum = DoubleArray(5)
    for (i in 0 until n) {
        val x = a + i * h
        sum[0] += f(x)
        sum[1] += f(x + h / 2.0)
        sum[2] += f(x + h)
        sum[3] += (f(x) + f(x + h)) / 2.0
        sum[4] += (f(x) + 4.0 * f(x + h / 2.0) + f(x + h)) / 6.0
    }
    val methods = listOf("leftRect", "midRect", "rightRect", "trapezium", "simpson")
    for (note in listOf("steps", "steps and fractions")) {
        for (i in 0..4) {
            print("$name integrated using ${methods[i]}\n")
            print("  from %.1f to %.1f (%d %s) = %.7f\n".format(Locale.ROOT, a, b, n, note, sum[i] * h))
        }
    }
}

fun main(args: Array<String>) {
    integrate("cube", 0.0, 1.0, 100) { it * it * it }
    integrate("reciprocal", 1.0, 100.0, 1_000) { 1.0 / it }
    integrate("identity", 0.0, 5000.0, 5_000_000) { it }
    integrate("identity", 0.0, 6000.0, 6_000_000) { it }
}
