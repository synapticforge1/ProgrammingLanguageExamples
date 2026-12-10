// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File

// Returns n when every character of the word is used exactly n times, else 0
fun isogramLevel(word: String): Int {
    val counts = word.lowercase().groupingBy { it }.eachCount().values
    if (counts.isEmpty()) return 0
    val n = counts.first()
    return if (counts.all { it == n }) n else 0
}

fun pyList(v: List<String>): String = v.joinToString(", ", "[", "]") { "'$it'" }

fun main() {
    val words = File("rsc/unixdict.txt").readLines().map { it.trim() }
    val isograms = words.groupBy { isogramLevel(it) }
        .filterKeys { it > 0 }
        .mapValues { (_, v) -> v.sortedWith(compareByDescending<String> { it.length }.thenBy { it }) }

    val keys = isograms.keys.sortedDescending()
    for (k in keys) {
        if (k > 1) println("(${isograms[k]!!.size}) $k-isograms: ${pyList(isograms[k]!!)}")
    }

    val minChars = 10
    val large = (isograms[1] ?: listOf()).filter { it.length > minChars }
    println("\n(${large.size}) heterograms with more than $minChars chars:")
    println(pyList(large))
}
