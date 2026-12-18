// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to walk rsc for .mp3 files and sort the names. See ATTRIBUTION.md.
import java.io.File

fun walkDirectory(dirPath: String, pattern: Regex): List<String> {
    val d = File(dirPath)
    require(d.exists() && d.isDirectory())
    return d.list()!!.filter { it.matches(pattern) }.sorted()
}

fun main() {
    val r = Regex("""^.*\.mp3$""")  // all .mp3 files
    val files = walkDirectory("rsc", r)
    for (file in files) println(file)
}
