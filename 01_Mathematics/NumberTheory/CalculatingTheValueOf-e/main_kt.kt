// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and kotlin.math.E, each rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import kotlin.math.abs
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

const val EPSILON = 1.0e-15

// 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
fun fmt(x: Double) = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

fun main(args: Array<String>) {
    var fact = 1L
    var e = 2.0
    var n = 2
    do {
        val e0 = e
        fact *= n++
        e += 1.0 / fact
    }
    while (abs(e - e0) >= EPSILON)
    println("Computed e = " + fmt(e))
    println("Real e = " + fmt(kotlin.math.E))
}
