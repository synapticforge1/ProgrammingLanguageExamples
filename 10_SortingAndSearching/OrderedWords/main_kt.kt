// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File

fun main() {
    val words = File("rsc/unixdict.txt").bufferedReader().use {
        var max = 0
        it.lineSequence()
            .filter { it.asSequence().windowed(2).all { it[0] <= it[1] } }
            .sortedByDescending(String::length)
            .takeWhile { word -> word.length >= max.also { max = word.length } }
            .toList()
    }
    words.forEach(::println)
}
