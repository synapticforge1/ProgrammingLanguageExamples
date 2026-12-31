// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
import java.util.Locale

const val M = 2147483647L
var state = 1L

fun coordinate(): Long {
    state = state * 48271 % M
    return 2 * state - M
}

fun mcPi(n: Int): Double {
    var inside = 0
    (1..n).forEach {
        val x = coordinate()
        val y = coordinate()
        if (x * x + y * y < M * M) inside++
    }
    return 4.0 * inside / n
}

fun main() {
    for (n in listOf(1_000, 1_000_000, 10_000_000)) {
        // Note (Java and Kotlin): String.format follows the system's language (3,14 on a German system); Locale.ROOT gives a point.
        println(String.format(Locale.ROOT, "%.7f", mcPi(n)))
    }
}
