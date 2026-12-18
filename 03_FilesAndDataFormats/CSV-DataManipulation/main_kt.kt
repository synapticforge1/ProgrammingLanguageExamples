// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to work in work_kt/ on a copy of rsc/data.csv (D82); sumBy is deprecated, so sumOf; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.File

// Windows can briefly hold a deleted file, so removal retries.
fun removeWork(work: File) {
    for (i in 0 until 50) {
        work.deleteRecursively()
        if (!work.exists()) return
        Thread.sleep(20)
    }
    throw IllegalStateException("cannot remove work_kt")
}

fun main() {
    val work = File("work_kt")
    removeWork(work)
    work.mkdir()
    File("rsc/data.csv").copyTo(File(work, "example.csv"))

    val lines = File(work, "example.csv").readLines().toMutableList()
    lines[0] += ",SUM"
    for (i in 1 until lines.size) {
        lines[i] += "," + lines[i].split(',').sumOf { it.toInt() }
    }
    val text = lines.joinToString("\n")
    File(work, "example2.csv").writeText(text)  // write to new file
    println(text)  // print to console
    removeWork(work)
}
