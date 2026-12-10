// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (Unicode words, ties in first-seen order). See ATTRIBUTION.md.
import java.io.File

fun main() {
    val text = File("rsc/les_mis_135-0.txt").readText().lowercase()
    val r = Regex("""[\p{L}\p{N}_]+""")
    val matches = r.findAll(text)
    // groupBy keeps first-seen order and sortedByDescending is stable, so ties keep first-seen order
    val wordGroups = matches.map { it.value }
                    .groupBy { it }
                    .map { Pair(it.key, it.value.size) }
                    .sortedByDescending { it.second }
                    .take(10)
    println("%10s %6s".format("WORD", "COUNT"))
    for ((word, freq) in wordGroups)
        println("%10s %6d".format(word, freq))
}
