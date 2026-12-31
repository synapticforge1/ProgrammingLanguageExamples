// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints what main_py.py prints: each step of the scan that hits a root or passes one. The secant refinement of the root is left out.
import java.util.Locale

fun f(x: Double) = x * x * x - 3.0 * x * x + 2.0 * x

fun main() {
    val step = 1.0e-3
    var x = -1.0
    var s = f(x) > 0.0
    while (x <= 3.0) {
        val value = f(x)
        if (value == 0.0)
            println("Root found at ${"%e".format(Locale.ROOT, x)}")
        else if ((value > 0.0) != s)
            println("Root found near ${"%e".format(Locale.ROOT, x)}")
        s = value > 0.0
        x += step
    }
}
