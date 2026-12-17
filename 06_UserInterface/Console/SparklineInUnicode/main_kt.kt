// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
import java.io.FileDescriptor
import java.io.FileOutputStream
import java.io.PrintStream

internal const val bars = "▁▂▃▄▅▆▇█"
internal const val n = bars.length

fun <T: Number> Iterable<T>.toSparkline(): String {
    val doubles = map { it.toDouble() }
    val min = doubles.minOrNull()!!
    val max = doubles.maxOrNull()!!
    val range = max - min
    println("  min: %.6f; max: %.6f".format(java.util.Locale.ROOT, min, max))
    return "  " + doubles.fold("") { line, d -> line + bars[minOf(n - 1, ((d - min) / range * n).toInt())] }
}

fun String.toSparkline() = trim().split(Regex("[\\s,]+")).map { it.toDouble() }.toSparkline()

fun main(args: Array<String>) {
    System.setOut(PrintStream(FileOutputStream(FileDescriptor.out), true, "UTF-8"))
    for (s in listOf("0 0 1 1", " 0 1 19 20", " 0 999 4000 4999 7000 7999",
                     "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1", "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ")) {
        println()
        println("Numbers: " + s)
        println(s.toSparkline())
    }
}
