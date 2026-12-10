// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File

fun main() {
    val rx = Regex("""\s+""")
    val file = File("rsc/readings.txt")
    var count = 0
    var invalid = 0
    var allGood = 0
    val map = linkedMapOf<String, Int>()
    file.forEachLine { line ->
        count++
        val fields = line.trim().split(rx)
        val date = fields[0]
        if (fields.size == 49) {
            map[date] = (map[date] ?: 0) + 1
            var good = 0
            for (i in 2 until fields.size step 2) {
                if (fields[i].toInt() >= 1) {
                    good++
                }
            }
            if (good == 24) allGood++
        }
        else invalid++
    }
    println("File = rsc/readings.txt")
    println("\nDuplicated dates:")
    for ((k, v) in map) {
        if (v > 1) println("  $k ($v times)")
    }
    println("\nTotal number of records   : $count")
    var percent = invalid.toDouble() / count * 100.0
    println("Number of invalid records : $invalid (${"%.2f".format(percent)}%)")
    percent = allGood.toDouble() / count * 100.0
    println("Number which are all good : $allGood (${"%.2f".format(percent)}%)")
}
