// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), reading in-memory text streams (StringReader) instead of files for the shared test data. See ATTRIBUTION.md.
import java.io.BufferedReader
import java.io.StringReader

fun mergeN(inputs: List<String>) {
    val readers: List<BufferedReader> = inputs.map { BufferedReader(StringReader(it)) }
    var lines = readers.map { it.readLine() }.toMutableList()
    while (lines.any { it != null }) {
        val line = lines.filterNotNull().min()
        val index = lines.indexOf(line)
        println(line)
        lines[index] = readers[index].readLine()
    }
    readers.forEach { it.close() }
}

fun main() {
    val streams = listOf(
        "ant\ncat\nemu\nhen\n",
        "bee\ncat\ndog\nhen\nowl\n",
        "ape\nbat\ndog\nfox\nyak\n",
    )
    mergeN(streams)
}
