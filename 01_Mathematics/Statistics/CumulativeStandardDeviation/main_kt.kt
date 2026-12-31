// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
// A stateful class that takes one number at a time.
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

class CumStdDev {
    private var n = 0
    private var sum = 0.0
    private var sum2 = 0.0

    fun sd(x: Double): Double {
        n++
        sum += x
        sum2 += x * x
        return Math.sqrt(sum2 / n - sum * sum / n / n)
    }
}

// 14 significant digits (D74); toString gives the shortest form, with ".0" on a whole number
fun fmt(x: Double) = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

fun main(args: Array<String>) {
    val testData = doubleArrayOf(2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0)
    val csd = CumStdDev()
    for (d in testData) println("${d.toInt()}, ${fmt(csd.sd(d))}")
}
