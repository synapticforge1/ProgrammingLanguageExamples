// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to walk the fixture tree rsc/music and print the matches as sorted relative paths. See ATTRIBUTION.md.
import java.io.File

fun walkDirectoryRecursively(dirPath: String, pattern: Regex): Sequence<String> {
    val d = File(dirPath)
    require (d.exists() && d.isDirectory())
    return d.walk().filter { it.isFile && it.name.matches(pattern) }
        .map { it.relativeTo(d).path.replace('\\', '/') }.sorted().distinct() }

fun main(args: Array<String>) {
    val r = Regex("""^.*\.mp3$""")  // all files whose name ends in .mp3
    val files = walkDirectoryRecursively("rsc/music", r)
    for (file in files) println(file)
}
