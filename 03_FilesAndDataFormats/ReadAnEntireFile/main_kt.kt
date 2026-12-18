// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File

fun main(args: Array<String>) {
    println(File("rsc/input.txt").readText(charset = Charsets.UTF_8))
}
