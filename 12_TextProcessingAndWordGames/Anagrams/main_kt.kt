// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.BufferedReader
import java.io.FileReader
import kotlin.math.max

fun main() {
    val reader = BufferedReader(FileReader("rsc/unixdict.txt"))
    val anagrams = linkedMapOf<String, MutableList<String>>()   // first-seen key order
    var count = 0
    var word = reader.readLine()
    while (word != null) {
        val chars = word.toCharArray()
        chars.sort()
        val key = chars.joinToString("")
        if (!anagrams.containsKey(key)) anagrams[key] = mutableListOf()
        anagrams[key]?.add(word)
        count = max(count, anagrams[key]?.size ?: 0)
        word = reader.readLine()
    }
    reader.close()
    anagrams.values
        .filter { it.size == count }
        .forEach { println(it.joinToString(", ", "[", "]") { w -> "'" + w + "'" }) }
}
