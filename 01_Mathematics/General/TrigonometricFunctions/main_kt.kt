// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Each value is printed rounded to 14 significant digits, a tie to the even digit (D74; String.format would round a tie up).
import kotlin.math.*

fun g14(x: Double): String =
    java.math.BigDecimal(x).round(java.math.MathContext(14, java.math.RoundingMode.HALF_EVEN)).stripTrailingZeros().toPlainString()

fun main() {
    fun Double.toDegrees() = this * 180 / PI
    val angle = PI / 4

    val sine = sin(angle)
    println("Sine: ${g14(sine)} ${g14(sin(45.0 * PI / 180))}")
    val cosine = cos(angle)
    println("Cosine: ${g14(cosine)} ${g14(cos(45.0 * PI / 180))}")
    val tangent = tan(angle)
    println("Tangent: ${g14(tangent)} ${g14(tan(45.0 * PI / 180))}")

    val asin = asin(sine)
    println("Arcsine: ${g14(asin)} ${g14(asin.toDegrees())}")
    val acos = acos(cosine)
    println("Arccosine: ${g14(acos)} ${g14(acos.toDegrees())}")
    val atan = atan(tangent)
    println("Arctangent: ${g14(atan)} ${g14(atan.toDegrees())}")
}
