// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import java.util.Calendar
import java.util.TimeZone

fun main() {
    val ms = System.currentTimeMillis()
    val utc = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply { timeInMillis = ms }
    System.err.println("%1\$tF %1\$tT UTC".format(utc))
    val year = utc.get(Calendar.YEAR)
    println("System time read: year >= 2025: ${year >= 2025}")
}
