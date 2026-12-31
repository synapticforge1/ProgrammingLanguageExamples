// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out.
import java.util.Locale

typealias Deriv = (Double) -> Double  // only one parameter needed here

const val FMT = "%6.3f %6.3f"

fun euler(f: Deriv, y: Double, step: Int, end: Int) {
    var yy = y
    for (t in 0..end step step) {
        println(FMT.format(Locale.ROOT, t.toDouble(), yy))
        yy += step * f(yy)
    }
}

fun cooling(temp: Double) = -0.07 * (temp - 20.0)

fun main() {
    euler(::cooling, 100.0, 10, 100)
}
