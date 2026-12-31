// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py; BigDecimal gives the exact 11-decimal text). The Angle class keeps the RC fold into -180 to +180, now with fmod by 360 so wide inputs work. See ATTRIBUTION.md.
import java.io.PrintStream
import java.math.BigDecimal
import java.math.RoundingMode

class Angle(d: Double) {
    val value = d
    operator fun minus(other: Angle): Angle = Angle(fold(this.value - other.value))

    companion object {
        fun fold(d: Double): Double {
            val r = d % 360.0
            return if (r < -180.0) r + 360.0 else if (r >= 180.0) r - 360.0 else r
        }
    }
}

fun fmt(x: Double): String {
    val s = BigDecimal(x).setScale(11, RoundingMode.HALF_EVEN).toPlainString()
    return s.padStart(19)
}

fun main() {
    val out = PrintStream(System.out, false, "UTF-8")
    val anglePairs = arrayOf(
         20.0 to 45.0,
        -45.0 to 45.0,
        -85.0 to 90.0,
        -95.0 to 90.0,
        -45.0 to 125.0,
        -45.0 to 145.0,
         29.4803 to -88.6381,
        -78.3251 to -159.036,
        -70099.74233810938 to 29840.67437876723,
        -165313.6666297357 to 33693.9894517456,
         1174.8380510598456 to -154146.66490124757,
         60175.77306795546 to 42213.07192354373
    )
    out.println(".-------- b1 --------.-------- b2 --------.-------- db --------.")
    for (ap in anglePairs) {
        val diff = Angle(ap.second) - Angle(ap.first)
        out.println("| " + fmt(ap.first) + "| " + fmt(ap.second) + "| " + fmt(diff.value) + "|")
    }
    out.flush()
}
