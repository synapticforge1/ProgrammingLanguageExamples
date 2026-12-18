// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to work in work_kt/ (D82); Kotlin's %g keeps trailing zeros, so formatG builds C's %g from %e; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.File
import java.util.Locale

// Windows can briefly hold a deleted file, so removal retries.
fun removeWork(work: File) {
    for (i in 0 until 50) {
        work.deleteRecursively()
        if (!work.exists()) return
        Thread.sleep(20)
    }
}

fun strip(s: String): String =
    if (s.contains('.')) s.trimEnd('0').trimEnd('.') else s

// C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
fun formatG(v: Double, prec: Int): String {
    val parts = String.format(Locale.ROOT, "%.${prec - 1}e", v).split("e")
    val exp = parts[1].toInt()
    if (exp < -4 || exp >= prec) {
        val a = Math.abs(exp)
        return strip(parts[0]) + "e" + (if (exp < 0) "-" else "+") + (if (a < 10) "0" else "") + a
    }
    return strip(String.format(Locale.ROOT, "%.${prec - 1 - exp}f", v))
}

fun main() {
    val work = File("work_kt")
    removeWork(work)
    work.mkdir()
    val x = doubleArrayOf(1.0, 2.0, 3.0, 1e11)
    val y = doubleArrayOf(1.0, 1.4142135623730951, 1.7320508075688772, 316227.76601683791)
    val xp = 3
    val yp = 5
    val writer = File(work, "sqrt.dat").writer()
    writer.use {
        for (i in 0 until x.size) {
            val s = formatG(x[i], xp) + "\t" + formatG(y[i], yp) + "\n"
            writer.write(s)
        }
    }
    // check: read the file back and print it
    print(File(work, "sqrt.dat").readText())
    removeWork(work)
}
