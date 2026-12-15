// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
import java.util.Calendar

fun main() {
    val ms = System.currentTimeMillis()
    System.err.println("%tc".format(ms))
    val year = Calendar.getInstance().apply { timeInMillis = ms }.get(Calendar.YEAR)
    println("System time read: year >= 2025: ${year >= 2025}")
}
