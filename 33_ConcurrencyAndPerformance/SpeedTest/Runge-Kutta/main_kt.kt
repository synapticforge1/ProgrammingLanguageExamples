// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
import java.util.Locale
import kotlin.math.sqrt

const val END = 10.0

fun slope(t: Double, y: Double) = t * sqrt(y)

// The textbook form: works for any slope function and keeps every point. An inline function has no cost for calling `f`.
inline fun general(steps: Int, f: (Double, Double) -> Double): Double {
    val h = END / steps
    val ys = DoubleArray(steps + 1)
    ys[0] = 1.0
    for (i in 0..<steps) {
        val t = i * h
        val y = ys[i]
        val k1 = h * f(t, y)
        val k2 = h * f(t + h / 2, y + k1 / 2)
        val k3 = h * f(t + h / 2, y + k2 / 2)
        val k4 = h * f(t + h, y + k3)
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6
    }
    return ys[steps]
}

// The same method with the slope written into the loop, and only the last point kept.
fun writtenOut(start: Double, steps: Int): Double {
    val h = END / steps
    val half = h / 2
    val sixth = h / 6
    var y = start
    for (i in 0..<steps) {
        val t = i * h
        val mid = t + half
        val a = t * sqrt(y)
        val b = mid * sqrt(y + half * a)
        val c = mid * sqrt(y + half * b)
        val d = (t + h) * sqrt(y + h * c)
        y += sixth * (a + 2 * (b + c) + d)
    }
    return y
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
inline fun extrapolation(steps: Int, f: (Double, Double) -> Double): Double {
    val h = END / steps
    var y = 1.0
    val table = DoubleArray(7)
    for (i in 0..<steps) {
        val t = i * h
        val first = f(t, y)
        for (k in table.indices) {
            val parts = 2 * (k + 1)
            val part = h / parts
            var before = y
            var now = y + part * first
            for (s in 1..<parts) {
                val next = before + 2 * part * f(t + s * part, now)
                before = now
                now = next
            }
            table[k] = (before + now + part * f(t + h, now)) / 2
            for (j in k - 1 downTo 0) {
                val ratio = parts.toDouble() / (2 * (j + 1))
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1)
            }
        }
        y = table[0]
    }
    return y
}

// Finishes one start value before it begins the next.
fun oneByOne(ys: DoubleArray, steps: Int) {
    for (i in ys.indices) ys[i] = writtenOut(ys[i], steps)
}

// Takes every start value one step further, then does the next step.
fun sideBySide(ys: DoubleArray, steps: Int) {
    val h = END / steps
    for (step in 0..<steps) oneStep(ys, step * h, h)
}

// The values do not depend on each other, so the JVM turns this loop into vector instructions. It is a function of its own
// because the JVM compiles a function that is called often better than a loop it is already running.
fun oneStep(ys: DoubleArray, t: Double, h: Double) {
    val half = h / 2
    val sixth = h / 6
    val mid = t + half
    val end = t + h
    for (i in ys.indices) {
        val y = ys[i]
        val a = t * sqrt(y)
        val b = mid * sqrt(y + half * a)
        val c = mid * sqrt(y + half * b)
        val d = end * sqrt(y + h * c)
        ys[i] = y + sixth * (a + 2 * (b + c) + d)
    }
}

fun reportOne(name: String, steps: Int, solve: (Int) -> Double) {
    val start = System.nanoTime()
    val y = solve(steps)
    val ms = (System.nanoTime() - start) / 1e6
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    val units = ((y - 676) * (1L shl 43)).toInt()
    println("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place".format(Locale.ROOT, name, steps, y, units))
    System.err.println("One start value, %s, %d steps: %.3f ms".format(Locale.ROOT, name, steps, ms))
}

fun reportMany(name: String, steps: Int, solve: (DoubleArray, Int) -> Unit) {
    val ys = DoubleArray(1000) { 1 + it / 100.0 }
    val start = System.nanoTime()
    solve(ys, steps)
    val ms = (System.nanoTime() - start) / 1e6
    println("%d start values, %s, %d steps: sum of y(10) = %.6f".format(Locale.ROOT, ys.size, name, steps, ys.sum()))
    System.err.println("%d start values, %s, %d steps: %.3f ms".format(Locale.ROOT, ys.size, name, steps, ms))
}

fun main() {
    reportOne("general", 1_000_000) { steps -> general(steps, ::slope) }
    reportOne("written out", 1_000_000) { steps -> writtenOut(1.0, steps) }
    reportOne("extrapolation", 10) { steps -> extrapolation(steps, ::slope) }
    reportMany("one by one", 1000, ::oneByOne)
    reportMany("side by side", 1000, ::sideBySide)
}
