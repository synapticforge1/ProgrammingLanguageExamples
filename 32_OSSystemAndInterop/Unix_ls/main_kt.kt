// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to byte order and current Kotlin. See ATTRIBUTION.md.
import java.io.File

fun ls(directory: String) {
    val d = File(directory)
    if (!d.isDirectory) {
        println("$directory is not a directory")
        return
    }
    d.listFiles()!!.map { it.name }
                   .sorted()  // ordinal (byte) order for these ASCII names
                   .forEach { println(it) }
}

fun main() {
    ls(".")  // the example folder
}
