// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (50 bins from min to max, counts instead of stars). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: java.util.Random().nextGaussian() on the JVM.
import java.util.Locale
import kotlin.math.*

var state = 1L

// the next uniform value, never 0
fun uniform(): Double {
    state = state * 48271 % 2147483647
    return state / 2147483647.0
}

fun normalStats(sampleSize: Int) {
    if (sampleSize < 1) return
    val r = DoubleArray(sampleSize)
    val h = IntArray(50) // all zero by default
    /*
       Generate 'sampleSize' normally distributed random numbers with mean 50 and SD 4
       and calculate in which box they will fall when drawing the histogram
    */
    for (i in 0 until sampleSize step 2) {
        val radius = 4 * sqrt(-2 * ln(uniform()))
        val angle = 2 * PI * uniform()
        r[i] = 50 + radius * cos(angle)
        if (i + 1 < sampleSize) r[i + 1] = 50 + radius * sin(angle)
    }
    val min = r.min()
    val max = r.max()
    val width = (max - min) / h.size
    for (x in r) h[min(((x - min) / width).toInt(), h.size - 1)]++ // the largest value lies on the last edge

    val mean = r.average()
    val sd = sqrt(r.map { (it - mean) * (it - mean) }.average())

    // Note (Kotlin on the JVM): format follows the system's language (0,500 on a German one), so Locale.ROOT fixes the decimal point.
    println("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values".format(Locale.ROOT, mean, sd, max, min, sampleSize))
    println("Histogram data:")
    for (i in h.indices) {
        val start = min + i * width
        println("Bin %d: [%.2f, %.2f] Count: %d".format(Locale.ROOT, i + 1, start, start + width, h[i]))
    }
}

fun main() {
    normalStats(100_000)
}
