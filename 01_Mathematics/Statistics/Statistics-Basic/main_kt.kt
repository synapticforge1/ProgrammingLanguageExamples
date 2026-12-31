// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data; the second method is added. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
import java.util.Locale

var state = 1L

fun nextDouble(): Double {
    state = state * 48271 % 2147483647
    return state / 2147483647.0
}

// Note (Kotlin on the JVM): format follows the system's language (0,500 on a German one), so Locale.ROOT fixes the decimal point.
fun String.fmt(vararg args: Any) = this.format(Locale.ROOT, *args)

fun basicStats(sampleSize: Int) {
    if (sampleSize < 1) return
    val r = DoubleArray(sampleSize)
    val h = IntArray(10) // all zero by default
    /*
       Generate 'sampleSize' random numbers in the interval [0, 1)
       and calculate in which box they will fall when drawing the histogram
    */
    for (i in 0 until sampleSize) {
        r[i] = nextDouble()
        h[(r[i] * 10).toInt()]++
    }

    val mean = r.average()
    val sd = Math.sqrt(r.map { (it - mean) * (it - mean) }.average())
    // the second method needs only the sums of the numbers and of their squares
    val sx = r.sum()
    val sxx = r.sumOf { it * it }
    val sd2 = Math.sqrt(sampleSize * sxx - sx * sx) / sampleSize

    println("\n##\n## $sampleSize numbers\n##")
    println("  Naive  method: sd: %8.6f, mean: %8.6f".fmt(sd, mean))
    println("  Second method: sd: %8.6f, mean: %8.6f\n".fmt(sd2, sx / sampleSize))

    // Draw a histogram of the data with interval 0.1
    // The longest bar has 50 characters
    val most = h.max()
    for (i in 0..9) {
        print("%3.1f: ".fmt(i / 10.0))
        println("+".repeat(h[i] * 50 / most))
    }
    println()
}

fun main() {
    val sampleSizes = intArrayOf(10, 100, 1_000, 10_000, 100_000)
    for (sampleSize in sampleSizes) basicStats(sampleSize)
}
