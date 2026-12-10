// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File

// Exact rounding of the double value (java.util.Formatter rounds the shortest decimal form half-up instead).
fun f3(x: Double): String = java.math.BigDecimal(x).setScale(3, java.math.RoundingMode.HALF_EVEN).toPlainString()

fun main(args: Array<String>) {
    val rx = Regex("""\s+""")
    val file = File("rsc/readings.txt")
    val fmt = "Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7s  Line_avg: %7s"
    var grandTotal = 0.0
    var readings = 0
    var date = ""
    var run = 0
    var maxRun = -1
    var finishLine = ""
    file.forEachLine { line ->
        val fields = line.trim().split(rx)
        date = fields[0]
        if (fields.size == 49) {
            var accept = 0
            var total = 0.0
            for (i in 1 until fields.size step 2) {
                if (fields[i + 1].toInt() >= 1) {
                    accept++
                    total += fields[i].toDouble()
                    if (run > maxRun) {
                        maxRun = run
                        finishLine = date
                    }
                    run = 0
                }
                else run++
            }
            grandTotal += total
            readings += accept
            val avg = if (accept > 0) total / accept else 0.0
            println(fmt.format(java.util.Locale.US, date, 24 - accept, accept, f3(total), f3(avg)))
        }
        else println("Line:  $date does not have 49 fields and has been ignored")
    }

    if (run > maxRun) {
        maxRun = run
        finishLine = date
    }
    val average = if (readings > 0) grandTotal / readings else 0.0
    println("\nFile     = ${file.name}")
    println("Total    = ${f3(grandTotal).padStart(7)}")
    println("Readings = $readings")
    println("Average  = ${f3(average).padEnd(7)}")
    println("\nMaximum run of $maxRun consecutive false readings")
    println("ends at line starting with date: $finishLine")
}
