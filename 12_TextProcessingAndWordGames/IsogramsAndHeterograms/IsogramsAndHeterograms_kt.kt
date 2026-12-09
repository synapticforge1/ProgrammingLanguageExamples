import java.io.File

fun main() {
    val words = File("unixdict.txt").readLines()
    val isograms = words.groupBy { word ->
        val charCounts = word.toLowerCase().groupingBy { it }.eachCount().values
        if (charCounts.distinct().size == 1) charCounts.first() else null
    }.filterKeys { it != null }
     .mapValues { (_, v) -> v.sortedWith(compareByDescending<String> { it.length }.thenBy { it }) }

    val keys = isograms.keys.filterNotNull().sorted().reversed()
    keys.forEach { k ->
        if (k > 1) println("(${isograms[k]?.size}) ${k}-isograms: ${isograms[k]}")
    }

    val minChars = 10
    val largeHeterograms = isograms[1]?.filter { it.length > minChars } ?: listOf()
    println("\n(${largeHeterograms.size}) heterograms with more than $minChars chars:")
    largeHeterograms.forEach { println(it) }
}